# Storage Examples

The following are some NixOS specific considerations for specific storage mechanisms with kubernetes/k3s.

## Longhorn

NixOS configuration required for Longhorn:

```
environment.systemPackages = [ pkgs.nfs-utils ];
services.openiscsi = {
  enable = true;
  name = "${config.networking.hostName}-initiatorhost";
};
```

The Longhorn container has trouble with the NixOS path. Solution is to override PATH environment variable, such as:

```
PATH: /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/run/wrappers/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin
```

**Kyverno Policy for Fixing Longhorn Container for NixOS**

Kyverno 1.20 removed the legacy `kyverno.io/v1` policy engine, so the `ClusterPolicy` that used
to be documented here no longer enforces anything. The CEL-based `MutatingPolicy` replacement
needs care: a policy whose `matchConstraints` are exactly `v1/pods` has autogen enabled by
default, and autogen rewrites `applyConfiguration` expressions but **not** `jsonPatch`
expressions ([kyverno#18518](https://github.com/kyverno/kyverno/issues/18518)). The generated
rule for Jobs/Deployments then evaluates `object.spec.containers` against a controller object,
fails with `no such key: containers`, and - because `failurePolicy` defaults to `Fail` - denies
it. Longhorn's nightly backup runs as a Job, so this silently stops backups.

Hence two policies: one for Pods with autogen explicitly disabled, one for Jobs against the
pod-template path, both failing open.

```
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: longhorn-nixos-path
  namespace: longhorn-system
data:
  PATH: /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/run/wrappers/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin
---
apiVersion: policies.kyverno.io/v1
kind: MutatingPolicy
metadata:
  name: longhorn-nixos-add-env-var
spec:
  autogen:
    podControllers:
      controllers: []      # must stay empty, see kyverno#18518
  failurePolicy: Ignore    # a best-effort PATH injection must never block a workload
  matchConstraints:
    namespaceSelector:
      matchLabels:
        kubernetes.io/metadata.name: longhorn-system
    resourceRules:
      - apiGroups: [""]
        apiVersions: ["v1"]
        operations: ["CREATE"]
        resources: ["pods"]
  mutations:
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          object.spec.containers
            .filter(c, has(c.envFrom) &&
              !c.envFrom.exists(e, has(e.configMapRef) && e.configMapRef.name == "longhorn-nixos-path"))
            .map(c, JSONPatch{
              op: "add",
              path: "/spec/containers/" + string(object.spec.containers.indexOf(c)) + "/envFrom/-",
              value: {"configMapRef": {"name": "longhorn-nixos-path"}}
            })
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          object.spec.containers
            .filter(c, !has(c.envFrom))
            .map(c, JSONPatch{
              op: "add",
              path: "/spec/containers/" + string(object.spec.containers.indexOf(c)) + "/envFrom",
              value: [{"configMapRef": {"name": "longhorn-nixos-path"}}]
            })
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          has(object.spec.initContainers) ?
            object.spec.initContainers
              .filter(c, has(c.envFrom) &&
                !c.envFrom.exists(e, has(e.configMapRef) && e.configMapRef.name == "longhorn-nixos-path"))
              .map(c, JSONPatch{
                op: "add",
                path: "/spec/initContainers/" + string(object.spec.initContainers.indexOf(c)) + "/envFrom/-",
                value: {"configMapRef": {"name": "longhorn-nixos-path"}}
              })
            : []
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          has(object.spec.initContainers) ?
            object.spec.initContainers
              .filter(c, !has(c.envFrom))
              .map(c, JSONPatch{
                op: "add",
                path: "/spec/initContainers/" + string(object.spec.initContainers.indexOf(c)) + "/envFrom",
                value: [{"configMapRef": {"name": "longhorn-nixos-path"}}]
              })
            : []
---
# Longhorn's backup/restore work runs as Jobs: same injection, pod-template paths.
# Longhorn's own Jobs have no initContainers; if yours do, add the two initContainer
# mutations from the Pod policy above against /spec/template/spec/initContainers.
apiVersion: policies.kyverno.io/v1
kind: MutatingPolicy
metadata:
  name: longhorn-nixos-add-env-var-jobs
spec:
  failurePolicy: Ignore
  matchConstraints:
    namespaceSelector:
      matchLabels:
        kubernetes.io/metadata.name: longhorn-system
    resourceRules:
      - apiGroups: ["batch"]
        apiVersions: ["v1"]
        operations: ["CREATE"]
        resources: ["jobs"]
  mutations:
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          object.spec.template.spec.containers
            .filter(c, has(c.envFrom) &&
              !c.envFrom.exists(e, has(e.configMapRef) && e.configMapRef.name == "longhorn-nixos-path"))
            .map(c, JSONPatch{
              op: "add",
              path: "/spec/template/spec/containers/" +
                    string(object.spec.template.spec.containers.indexOf(c)) + "/envFrom/-",
              value: {"configMapRef": {"name": "longhorn-nixos-path"}}
            })
    - patchType: JSONPatch
      jsonPatch:
        expression: |
          object.spec.template.spec.containers
            .filter(c, !has(c.envFrom))
            .map(c, JSONPatch{
              op: "add",
              path: "/spec/template/spec/containers/" +
                    string(object.spec.template.spec.containers.indexOf(c)) + "/envFrom",
              value: [{"configMapRef": {"name": "longhorn-nixos-path"}}]
            })
```

## NFS

NixOS configuration required for NFS:

```
boot.supportedFilesystems = [ "nfs" ];
services.rpcbind.enable = true;
```

## Rook/Ceph

In order to support Rook/Ceph, the following NixOS kernelModule configuration is required:

```
  boot.kernelModules = [ "rbd" ];
```

## ZFS ContainerD Support

The [ZFS snapshotter](https://github.com/containerd/zfs) can be enabled for k3s' embedded ContainerD though it requires mounting a dataset to a specific path used by k3s: `/var/lib/rancher/k3s/agent/containerd/io.containerd.snapshotter.v1.zfs`

For example:

```bash
$ zfs create -o mountpoint=/var/lib/rancher/k3s/agent/containerd/io.containerd.snapshotter.v1.zfs <zpool name>/containerd
```

You can now configure k3s to use zfs by passing the `--snapshotter` flag.

```
services.k3s = {
  ...
  extraFlags = [
    "--snapshotter=zfs"
  ];
```
