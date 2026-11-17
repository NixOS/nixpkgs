import { satisfies } from 'semver'
import type { Metadata } from './index.js'

export function applyGypfileWorkaround(
  fetcherVersion: number,
  pnpmVersion: string,
  data: Metadata,
) {
  if (fetcherVersion >= 6) {
    // Do not apply workaround for future fetcher versions
    return
  }
  if (!satisfies(pnpmVersion, '>=11.28.0 <12.0.0')) {
    // See https://github.com/pnpm/pnpm/commit/d44a0978a62c3ce5f13530e41a0a9a93be0b6a54
    return
  }
  // this is either not present or a boolean. Check for undefined specifically
  if (data.manifest?.gypfile === undefined) {
    return
  }
  delete data.manifest.gypfile
}
