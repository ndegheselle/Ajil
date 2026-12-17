import { adminRelease, apiRelease } from '@features/version/api/version.api';
import { releaseLabel } from '@features/version/models/version';
import { onMounted, ref } from 'vue';

/**
 * The versions the menu shows: the back office's, as the page loaded it, and the api's, asked once.
 * Each is undefined while unknown.
 */
export function useVersions() {
    const admin = releaseLabel(adminRelease());
    const api = ref<string>();

    onMounted(async () => {
        try {
            api.value = releaseLabel(await apiRelease());
        } catch {
            // An api out of reach, or from before the route: its version stays unknown, which is
            // what the menu says. Every other call reports the api being down.
        }
    });

    return { admin, api };
}
