import { activityMaterialMapper, materialMapper } from '@features/activities/api/material.mapper';
import { MaterialCategory } from '@features/activities/models/material';
import { aCatalogueMaterial, aCatalogueMaterialPayload, aMaterial, aMaterialPayload, fakeFileUrls } from '@tests';
import { describe, expect, it } from 'vitest';

const files = fakeFileUrls();

describe('activityMaterialMapper', () => {
    it('folds the catalogue material\'s name into the link, and leaves no trace of `expand`', () => {
        const link = activityMaterialMapper.toEntity(
            aMaterialPayload({ name: 'Rope', material: 'mat1', quantity: 'one per team' }),
            files,
        );

        expect(link).toMatchObject({ name: 'Rope', material: 'mat1', quantity: 'one per team' });
        expect(link).not.toHaveProperty('expand');
    });

    it('reads an unexpanded material as no name, rather than failing', () => {
        const link = activityMaterialMapper.toEntity(aMaterialPayload({ expand: {} }), files);

        expect(link.name).toBe('');
    });

    it('never writes the name back — renaming is the catalogue\'s, not the link\'s', () => {
        const payload = activityMaterialMapper.toPayload(
            aMaterial({ id: 'amt1', activity: 'act1', material: 'mat1', name: 'Rope', quantity: '2' }),
        );

        expect(payload).not.toHaveProperty('name');
        expect(payload).toMatchObject({ activity: 'act1', material: 'mat1', quantity: '2' });
    });
});

describe('materialMapper', () => {
    it('reads no category, stored as the empty string, as none', () => {
        expect(materialMapper.toEntity(aCatalogueMaterialPayload({ category: '' as MaterialCategory }), files).category).toBeNull();
    });

    it('writes none back as the empty string the backend stores', () => {
        expect(materialMapper.toPayload(aCatalogueMaterial({ category: null }))).toMatchObject({ category: '' });
    });

    it('leaves the category out of an update that does not carry one, so a rename keeps it', () => {
        expect(materialMapper.toPayload({ name: 'Long rope' })).toEqual({ name: 'Long rope' });
    });
});
