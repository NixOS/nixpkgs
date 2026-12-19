--[[--
- open the `stalwart-cli apply` .ndjson input (arg #1) and stalwart json schema (path in arg #3)
- recursively walk through all entries in the `stalwart-cli apply` plan and
	- note down definitions of and references to IDs, resolving them when possible, building a dependency graph
	- report any type errors
	- report any ID references without a corresponding definition
- if checking was successful, do a topological sort of the entries, ensuring definitions come before references
- write to the output file (path in arg #2)
--]]--

-- startup
local input, output_path, schema_path, should_reload = ...
assert(input and output_path and schema_path, "missing args")
should_reload = should_reload == "--reload"

local json = require("dkjson")
local json_object_mt = { __jsontype = "object" }

-- friendly name for a given type
local function nameof(ty)
	if type(ty) == "string" then return ty
	elseif ty == nil then return "(nil type)"
	elseif ty == false then return "(server set)"
	elseif ty.kind == "nullable" then return nameof(ty.of) .. "?"
	elseif ty.kind == "prim" then
		local fmt, min, max = ty.data.format, ty.data.min, ty.data.max
		if fmt or min or max then
			local segments = { ty.ty, "<" }
			if fmt then table.insert(segments, fmt) end
			if min or max then
				if fmt then table.insert(segments, " ") end
				if min then table.insert(segments, tostring(min)) end
				table.insert(segments, "..")
				if max then
					table.insert(segments, "=")
					table.insert(segments, tostring(max))
				end
			end
			table.insert(segments, ">")
			return table.concat(segments)
		else return ty.ty end
	elseif ty.kind == "ref" then return "id<" .. nameof(ty.of) .. ">"
	elseif ty.kind == "list" then return "list<" .. nameof(ty.of) .. ">"
	elseif ty.kind == "set" then return "set<" .. nameof(ty.of) .. ">"
	elseif ty.kind == "map" then return "map<" .. nameof(ty.key) .. "," .. nameof(ty.val) .. ">"
	elseif ty.kind == "obj" or ty.kind == "var" then return ty.name
	elseif ty.kind == "enum" then return "enum<" .. ty.name .. ">" end
end

-- `type` specialized for json, since json.decode always sets metatables for tables so __jsontype is `array` or `object`
local function jty(val)
	if val == json.null then return "null" end
	local meta = getmetatable(val)
	return meta and meta.__jsontype or type(val)
end

local schema
do
	local fi = assert(io.open(schema_path), "failed to open schema file")
	schema = json.decode((assert(fi:read("*a"), "failed to read schema file")))
	assert(io.close(fi), "failed to close schema file")
end

-- take the schema and convert it into a more understandable form
local dependencies = {}
local behaviors = {}
do
	local seen = {}

	local function nullable(of) return { kind = "nullable", of = of } end
	local function prim(ty, data) return { kind = "prim", ty = ty, data = data } end
	local function ref(of) return { kind = "ref", of = of } end
	local function list(of, min) return { kind = "list", of = of, min } end
	local function set(of, min) return { kind = "set", of = of, min } end
	local function map(key, val) return { kind = "map", key = key, val = val } end
	local function obj(name, fields) return { kind = "obj", name = name, fields = fields } end
	local function var(name, variants) return { kind = "var", name = name, variants = variants } end
	local function enum(name, variants) return { kind = "enum", name = name, variants = variants } end

	-- remove the x: prefix
	local function dex(name)
		if name:sub(1, 2) == "x:" then return name:sub(3)
		else return name end
	end

	local walk_schema

	local function walk_ty(deps, ty)
		local out
		if ty.type == "boolean" or ty.type == "number" or ty.type == "string" then out = prim(ty.type, ty)
		elseif ty.type == "utcDateTime" then out = prim("datetime")
		elseif ty.type == "blobId" then out = prim("blob")
		elseif ty.type == "objectId" then
			out = ref(dex(ty.objectName))
			table.insert(deps, out.of)
		elseif ty.type == "object" then
			walk_schema(deps, ty.objectName)
			out = dex(ty.objectName)
		elseif ty.type == "objectList" then
			walk_schema(deps, ty.objectName)
			out = list(dex(ty.objectName))
		elseif ty.type == "map" then out = map(walk_ty(deps, ty.keyClass), walk_ty(deps, ty.valueClass))
		elseif ty.type == "set" then out = set(walk_ty(deps, ty.class))
		elseif ty.type == "enum" then
			local variants = {}
			for _, info in ipairs(schema.enums[ty.enumName] or {}) do variants[info.name] = true end
			out = enum(dex(ty.enumName), variants)
		end
		if out and ty.nullable then return nullable(out) end
		return out
	end

	function walk_schema(deps, name)
		if seen[name] then return behaviors[dex(name)] end
		seen[name] = true

		local res

		local sch = schema.schemas[name]
		if sch.type == "single" then
			local props = schema.fields[sch.schemaName].properties
			local fields = {}
			for key, prop in pairs(props) do
				fields[key] = prop.update ~= "serverSet" and walk_ty(deps, prop.type) or false
			end
			res = obj(dex(name), fields)
		elseif sch.type == "multiple" then
			local variants = {}
			for _, variant in ipairs(sch.variants) do
				local data
				if variant.schemaName then data = walk_schema(deps, variant.schemaName) end
				if not data then data = obj(dex(variant.schemaName or variant.name), {}) end
				data.fields["@type"] = prim("string", "discriminant")
				variants[variant.name] = data
			end
			res = var(dex(name), variants)
		end

		behaviors[dex(name)] = res
		return res
	end

	for name, info in pairs(schema.objects) do
		if info.type == "object" or info.type == "singleton" then
			local deps = {}
			walk_schema(deps, name)
			dependencies[dex(name)] = deps
		end
	end
end

-- recursively search through all the objects and find references
local entries = {}
local instances = {}
do
	local issues = 0

	local defined = {}
	local awaiting_definition = {}

	-- ~fancy~ error printer
	local ansi_red, ansi_grey, ansi_reset = "\27[0m\27[1;31m", "\27[0m\27[2;37m", "\27[0m"
	local function err(parent, msg, ...)
		print(("%s[error]%s %s %s// %s%s"):format(ansi_red, ansi_reset, msg:format(...), ansi_grey, parent, ansi_reset))
		issues = issues + 1
	end

	-- helper to check for id referent type mismatches
	local function check_id_ty_match(parent, id, got, expected)
		local expected_variant
		do
			-- sometimes id referent types are like "Account/Group", which means they expect to get a group account, so we split that here
			local pos = expected:find("/")
			if pos then
				expected_variant = expected:sub(pos + 1)
				expected = expected:sub(1, pos - 1)
			end
		end

		if got.ty ~= expected or (expected_variant and got.variant ~= expected_variant) then
			err(
				parent,
				"id referent mismatch at `#%s`, expected `id<%s>`, got `id<%s>`",
				id,
				expected_variant and (expected .. "::" .. expected_variant) or expected,
				got.variant and (got.ty .. "::" .. got.variant) or got.ty
			)
		end
	end

	-- main recursive walker, doing typechecking and finding id dependencies
	local function recursearch(ty, val, parent)
		local beh = ty
		while type(beh) == "string" do beh = behaviors[beh] end
		if beh == nil then return
		elseif beh == false then err(parent, "cannot modify server-set property")
		elseif beh.kind == "nullable" then
			if val == json.null then return end
			recursearch(beh.of, val, parent)
		elseif beh.kind == "prim" then
			if beh.ty == "boolean" and type(val) ~= "boolean" then err(parent, "expected `%s` to be a boolean (got `%s`)", nameof(beh), jty(val))
			elseif beh.ty == "number" then
				if type(val) ~= "number" then err(parent, "expected `%s` to be a number (got `%s`)", nameof(beh), jty(val))
				else
					if beh.data.min and val < beh.data.min then err(parent, "expected to be at least `%f`", beh.data.min) end
					if beh.data.max and val > beh.data.max then err(parent, "expected to be at most `%f`", beh.data.max) end
				end
			elseif (beh.ty == "string" or beh.ty == "datetime" or beh.ty == "blob") and type(val) ~= "string" then err(parent, "expected `%s` to be a string (got `%s`)", nameof(beh), jty(val)) end
		elseif beh.kind == "ref" then
			if jty(val) ~= "string" then return err(parent, "expected `%s` to be a string (got `%s`)", nameof(beh), jty(val)) end
			if val:sub(1, 1) == "#" then val = val:sub(2)
			else err(parent, "missing `#` prefix for `Id<%s>`: `%s`", beh.of, val) end

			print("ref " .. val .. " at " .. parent)

			if defined[val] then
				local def = defined[val]
				check_id_ty_match(parent, val, def, beh.of)
			else
				local new = { ty = beh.of, parent = parent }
				if awaiting_definition[val] then table.insert(awaiting_definition[val], new)
				else awaiting_definition[val] = { new } end
			end
		elseif beh.kind == "list" then
			if jty(val) ~= "array" then return err(parent, "expected `%s` to be an array of `%s` (got `%s`)", nameof(beh), beh.of, jty(val)) end
			if beh.min and #val < beh.min then err(parent, "expected at least `%d` items", beh.min) end
			-- if we don't do this, empty tables are encoded as arrays, which aren't valid
			local new = setmetatable({}, json_object_mt)
			for i, elem in ipairs(val) do
				new[tostring(i - 1)] = recursearch(beh.of, elem, parent .. "[" .. i .. "]") or elem
			end
			return new
		elseif beh.kind == "set" then
			if jty(val) ~= "array" then return err(parent, "expected `%s` to be a unique array of `%s` (got `%s`)", nameof(beh), nameof(beh.of), jty(val)) end
			if beh.min and #val < beh.min then err(parent, "expected at least `%d` items", beh.min) end
			-- see above
			local new = setmetatable({}, json_object_mt)
			for i, elem in ipairs(val) do
				local current = parent .. "[" .. i .. "]"
				elem = recursearch(beh.of, elem, current) or elem
				if new[elem] then err(current, "duplicate set key `%s`", elem) end
				new[elem] = true
			end
			return new
		elseif beh.kind == "map" then
			if jty(val) ~= "object" then return err(parent, "expected `%s` to be an object mapping `%s` to `%s` (got `%s`)", nameof(beh), nameof(beh.key), nameof(beh.val), jty(val)) end
			for k, v in pairs(val) do
				recursearch(beh.key, k, parent .. "[key `" .. k .. "`]")
				recursearch(beh.val, v, parent .. "[value for key `" .. k .. "`]")
			end
		elseif beh.kind == "obj" then
			if jty(val) ~= "object" then return err(parent, "expected object `%s` to be an object (got `%s`)", nameof(beh), jty(val)) end
			for k, v in pairs(val) do
				local vty = beh.fields[k]
				if not vty then return err(parent, "`%s` has unknown key `%s`", nameof(ty), k) end
				val[k] = recursearch(vty, v, parent .. "." .. k) or v
			end
		elseif beh.kind == "var" then
			if jty(val) ~= "object" then return err(parent, "expected multi-variant object `%s` to be an object (got `%s`)", nameof(beh), jty(val)) end
			local discriminant = val["@type"]
			if jty(discriminant) ~= "string" then return err(parent, "multi-variant object `%s` field `@type` must be a string (got `%s`)", nameof(beh), type(discriminant)) end
			local vty = beh.variants[discriminant]
			if not vty then return err(parent, "multi-variant type `%s` does not have variant `%s`", nameof(beh), discriminant) end
			recursearch(vty, val, ("(%s as %s::%s)"):format(parent, beh.name, discriminant))
		elseif beh.kind == "enum" then
			if jty(val) ~= "string" then return err(parent, "expected enum `%s` to be a string (got `%s`)", nameof(beh), type(val)) end
			if not beh.variants[val] then return err(parent, "enum `%s` does not have variant `%s`", nameof(beh), val) end
		else error("internal: unknown beh kind: " .. beh.kind) end
	end

	print(input)
	print("--- input json above ---")

	-- go through each ndjson entry and start walking
	local ln = 0
	for line in input:gmatch("([^\n]+)") do
		ln = ln + 1
		local op = json.decode(line, 1, json.null)

		if jty(op) ~= "object" then err("<line " .. ln .. ">", "expected line to be an object (got `%s`)", jty(op))
		elseif jty(op["@type"]) ~= "string" then err("<line " .. ln .. ">", "expected `@type` field to be a string (got `%s`)", jty(op))
		elseif jty(op.object) ~= "string" then err("<line " .. ln .. ">", "expected `object` field to be a string (got `%s`)", jty(op))
		elseif jty(op.value) ~= "object" then err("<operation: " .. op["@type"] .. " " .. op.object .. ">", "expected `value` field to be an object (got `%s`)", jty(op.value))
		elseif not behaviors[op.object] then err("<operation: " .. op["@type"] .. " " .. op.object .. ">", "unknown object type `%s`", op.object)
		else
			if op["@type"] == "update" then recursearch(op.object, op.value, "<" .. op.object .. ">")
			else
				local match_fields
				if jty(op.matchOn) == "array" then
					match_fields = op.matchOn
					for _, field in ipairs(match_fields) do
						-- quick and dirty way to trigger the condition
						if type(field) ~= "string" then match_fields = nil end
					end
				end
				if op.matchOn ~= nil and op.matchOn ~= json.null and op.matchOn ~= "*" and not match_fields then err("<operation: " .. op["@type"] .. " " .. op.object .. ">", "expected `matchOn` field to be null, \"*\", or an array of strings (got `%s`)", jty(op.matchOn)) end

				-- ignore empty object sets in upsert operations, so stalwart-cli doesn't complain about them
				if op["@type"] == "upsert" and not next(op.value) then goto continue end
				for id, val in pairs(op.value) do
					local parent = "<" .. op.object .. " #" .. id .. ">"
					if match_fields then
						for _, field in ipairs(match_fields) do
							if val[field] == nil then err(parent, "match field `%s` missing", field) end
						end
					end
					if defined[id] then err(parent, "duplicate id `%s` (other definition at <%s #%s>)", id, defined[id].op.object, id) end
					print("define " .. id)
					local entry = {
						op = op,

						ty = op.object,
						variant = val["@type"],
					}
					defined[id] = entry
					if awaiting_definition[id] then
						for _, waiter in ipairs(awaiting_definition[id]) do
							check_id_ty_match(waiter.parent, id, entry, waiter.ty)
						end
						awaiting_definition[id] = nil
					end
					recursearch(op.object, val, parent)
				end

				if op.scope ~= nil and op.scope ~= json.null then recursearch(op.object, op.scope, "<" .. op.object .. " scope>") end
			end
			table.insert(entries, op)
			if not instances[op.object] then instances[op.object] = {} end
			table.insert(instances[op.object], op)
		end
		::continue::
	end

	-- report any ids that went undefined
	for id, waiters in pairs(awaiting_definition) do
		for _, waiter in ipairs(waiters) do err(waiter.parent, "undefined id: %s", id) end
	end

	if issues > 0 then error(issues .. " issues were detected!") end
end

-- topo-sort the results, so dependencies come before their dependents
local result = {}
do
	local seen = {}

	local function visit(entry)
		if seen[entry] then return end
		seen[entry] = true

		for _, dep in ipairs(dependencies[entry.object]) do
			if instances[dep] then
				for _, instance in ipairs(instances[dep]) do visit(instance) end
			end
		end

		table.insert(result, entry)
	end

	for _, entry in ipairs(entries) do visit(entry) end
end
if should_reload then
	table.insert(result, {
		["@type"] = "create",
		object = "Action",
		value = {
			reload = {
				["@type"] = "ReloadSettings",
			},
		},
	})

	-- pack changed applications
	if instances.Application then
		table.insert(result, {
			["@type"] = "create",
			object = "Action",
			value = {
				updateApps = {
					["@type"] = "UpdateApps",
				},
			},
		})
	end

	-- after the reload, load spam filter rules from the configured URL
	local spam_settings = instances.SpamSettings and instances.SpamSettings[1].value
	if spam_settings and type(spam_settings.spamFilterRulesUrl) == "string" then
		table.insert(result, {
			["@type"] = "create",
			object = "Task",
			value = {
				updateSpamRules = {
					["@type"] = "SpamFilterMaintenance",
					maintenanceType = "updateRules",
				},
			},
		})
	end

	print("plan will reload stalwart")
else print("plan will not reload stalwart") end

-- collect every seen field and then sort them so we produce a consistent field ordering every time
-- lua `pairs` returns keys in an implementation-defined (read: nondeterministic) order, so we're explicitly sorting them
local field_order = {}
do
	local field_order_seen = {}

	local function recurse_fields(val)
		if type(val) ~= "table" then return end
		if #val > 0 then
			for _, v in pairs(val) do recurse_fields(v) end
		else
			for k, v in pairs(val) do
				if not field_order_seen[k] then
					field_order_seen[k] = true
					table.insert(field_order, k)
				end
				recurse_fields(v)
			end
		end
	end

	for _, op in ipairs(result) do recurse_fields(op) end

	table.sort(field_order)
end

-- write output to file
local output = assert(io.open(output_path, "w"), "failed to open output file")
for _, op in ipairs(result) do
	assert(output:write(json.encode(op, { keyorder = field_order })), "failed to write output")
	assert(output:write("\n"), "failed to write output")
end
assert(output:close(), "failed to close output file")
