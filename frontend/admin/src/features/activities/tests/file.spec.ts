import { fileMapper } from '@features/activities/api/file.mapper';
import { pictureOf } from '@features/activities/models/file';
import { aFile, aFilePayload, aPickedFile, fakeFileUrls } from '@tests';
import { describe, expect, it } from 'vitest';

const files = fakeFileUrls();

describe('fileMapper', () => {
    it('turns the stored file name into the url a template can read', () => {
        const stored = fileMapper.toEntity(
            aFilePayload({ id: 'res1', file: 'rules.pdf' }),
            files,
        );

        expect(stored.url).toBe('https://files.test/res1/rules.pdf');
        expect(stored).not.toHaveProperty('file');
    });

    it('has no url for a record carrying no file', () => {
        expect(fileMapper.toEntity(aFilePayload({ file: undefined }), files).url).toBe('');
    });

    it('sends the picked file on the way up, and never the url', () => {
        const file = aPickedFile('map.png');

        expect(fileMapper.toPayload({ name: 'map.png', step: 'stp1', file, url: 'https://files.test/x' }))
            .toEqual({ name: 'map.png', step: 'stp1', file });
    });
});

describe('pictureOf', () => {
    it('is the url of an image, query string or not', () => {
        expect(pictureOf(aFile({ url: 'https://files.test/map.PNG' }))).toBe('https://files.test/map.PNG');
        expect(pictureOf(aFile({ url: 'https://files.test/map.jpg?token=x' }))).toBe('https://files.test/map.jpg?token=x');
    });

    it('is empty for anything else, or no file at all', () => {
        expect(pictureOf(aFile({ url: 'https://files.test/rules.pdf' }))).toBe('');
        expect(pictureOf(aFile({ url: '' }))).toBe('');
    });
});
