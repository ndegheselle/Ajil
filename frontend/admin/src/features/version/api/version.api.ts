import { send } from '@/backend';
import type { Release } from '@features/version/models/version';

/** The api's own route (backend/api/version.go). */
const VERSION_ROUTE = '/api/version';

/** The version this back office runs, from the config.js its container wrote as it started. */
export function adminRelease(): Release {
    return { version: window.runtimeConfig?.version, commit: window.runtimeConfig?.commit };
}

/** The version the api runs. Throws when the api cannot be reached, or predates the route. */
export function apiRelease(): Promise<Release> {
    return send<Release>(VERSION_ROUTE, { method: 'GET' });
}
