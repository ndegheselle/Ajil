/** What a service says it runs: the tag deployed, and the commit its image was built from. */
export interface Release {
    version?: string;
    commit?: string;
}

/** How long a commit is shown: as long as git shows it, enough to find it. */
const SHORT_COMMIT_LENGTH = 7;

/**
 * `v1.4.0 (0437f38)`, or the version alone from an image built without its commit. None outside
 * a deploy, under the dev server, where there is no version to show.
 */
export function releaseLabel(release: Release): string | undefined {
    if (!release.version) return undefined;
    if (!release.commit) return release.version;
    return `${release.version} (${release.commit.slice(0, SHORT_COMMIT_LENGTH)})`;
}
