import { activityMaterialMapper, materialMapper } from '@features/activities/api/material.mapper';
import { MaterialCategory, MaterialManagement } from '@features/activities/models/material';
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
    it('reads no category and no management mode, stored as the empty string, as none', () => {
        const payload = aCatalogueMaterialPayload({ category: '' as MaterialCategory, management: '' as MaterialManagement });

        const material = materialMapper.toEntity(payload, files);

        expect(material).toMatchObject({ category: null, management: null });
    });

    it('writes none back as the empty string the backend stores', () => {
        const material = aCatalogueMaterial({ category: null, management: null });

        const payload = materialMapper.toPayload(material);

        expect(payload).toMatchObject({ category: '', management: '' });
    });

    it('leaves the category and management mode out of an update that does not carry them, so a rename keeps them', () => {
        const payload = materialMapper.toPayload({ name: 'Long rope' });

        expect(payload).toEqual({ name: 'Long rope' });
    });
});
