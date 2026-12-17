import { describe, expect, it } from 'vitest';
import { releaseLabel } from '@features/version/models/version';

describe('releaseLabel', () => {
    it('names the version and the start of its commit', () => {
        expect(releaseLabel({ version: 'v1.4.0', commit: '0437f385980e16ea6fab45c0a0ccf5fcb8e3cf7e' }))
            .toBe('v1.4.0 (0437f38)');
    });

    it('names the version alone for an image built without its commit', () => {
        expect(releaseLabel({ version: 'v1.4.0', commit: '' })).toBe('v1.4.0');
    });

    it('has none outside a deploy, where config.js names no version', () => {
        expect(releaseLabel({ version: '', commit: '' })).toBeUndefined();
        expect(releaseLabel({})).toBeUndefined();
    });
});
