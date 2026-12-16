import { resourceMapper, stepMapper } from '@features/activities/api/step.mapper';
import { pictureOf } from '@features/activities/models/step';
import {
    aMaterial,
    aMaterialPayload,
    aPickedFile,
    aResource,
    aResourcePayload,
    aStepPayload,
    aTip,
    aTipPayload,
    aWorkshopPayload,
    fakeFileUrls,
} from '@tests';
import { describe, expect, it } from 'vitest';

const files = fakeFileUrls();

describe('stepMapper', () => {
    it('reads its relations out of `expand`, and leaves no trace of it behind', () => {
        const rope = aMaterialPayload({ id: 'mat1', name: 'Rope' });

        const step = stepMapper.toEntity(
            aStepPayload({
                materials: ['mat1'],
                tips: ['tip1'],
                expand: { materials: [rope], tips: [aTipPayload({ id: 'tip1' })] },
            }),
            files,
        );

        expect(step.materials.map(material => material.name)).toEqual(['Rope']);
        expect(step.tips.map(tip => tip.id)).toEqual(['tip1']);
        expect(step).not.toHaveProperty('expand');
    });

    it('reads the stations it names, and writes them back as ids', () => {
        const payload = aStepPayload({ workshops: ['wks1'], expand: { workshops: [aWorkshopPayload({ id: 'wks1', name: 'Le laboratoire' })] } });

        const step = stepMapper.toEntity(payload, files);
        const written = stepMapper.toPayload({ workshops: step.workshops });

        expect(step.workshops.map(workshop => workshop.name)).toEqual(['Le laboratoire']);
        expect(written).toEqual({ workshops: ['wks1'] });
    });

    it('reads an unexpanded relation as empty, rather than as the ids it holds', () => {
        // PocketBase omits a relation that matched nothing instead of sending back an empty
        // array, so the two cases arrive the same way and mean the same thing here.
        const step = stepMapper.toEntity(aStepPayload({ materials: ['mat1'] }), files);

        expect(step.materials).toEqual([]);
        expect(step.resources).toEqual([]);
        expect(step.tips).toEqual([]);
    });

    it('writes relations back as ids — saving a step links its materials, it does not save them', () => {
        const payload = stepMapper.toPayload({
            description: '<p>Hide.</p>',
            materials: [aMaterial({ id: 'mat1' })],
            resources: [aResource({ id: 'res1' })],
            tips: [aTip({ id: 'tip1' })],
        });

        expect(payload).toEqual({
            description: '<p>Hide.</p>',
            materials: ['mat1'],
            resources: ['res1'],
            tips: ['tip1'],
        });
    });

    it('reads the stored picture as a url, and writes it only when it is replaced or removed', () => {
        const step = stepMapper.toEntity(aStepPayload({ visual: 'morse.png' as never }), files);
        const picked = new File(['x'], 'new.png');

        expect(step.visualUrl).not.toBe('');
        expect(stepMapper.toPayload(step)).not.toHaveProperty('visual');
        expect(stepMapper.toPayload({ ...step, visualFile: picked }).visual).toBe(picked);
        expect(stepMapper.toPayload({ ...step, visual: '' as never }).visual).toBe('');
    });

    it('reads its actions as text only, trimmed, and none when the column holds no list', () => {
        const read = (actions: unknown) => stepMapper.toEntity(aStepPayload({ actions }), files).actions;

        expect(read([' Hide the chest ', '', '   ', 3, null, 'Light the lamps'])).toEqual(['Hide the chest', 'Light the lamps']);
        // A step written before the column existed holds null.
        expect(read(null)).toEqual([]);
        expect(read({ first: 'Hide the chest' })).toEqual([]);
    });

    it('writes its actions without the rows the editor left blank', () => {
        expect(stepMapper.toPayload({ actions: ['Hide the chest', '  ', ' Light the lamps'] }).actions)
            .toEqual(['Hide the chest', 'Light the lamps']);
    });

    it('leaves out a relation the caller did not mention, so an update stays partial', () => {
        expect(stepMapper.toPayload({ description: '<p>Hide.</p>' }))
            .toEqual({ description: '<p>Hide.</p>' });
    });
});

describe('resourceMapper', () => {
    it('turns the stored file name into the url a template can read', () => {
        const resource = resourceMapper.toEntity(
            aResourcePayload({ id: 'res1', file: 'rules.pdf' }),
            files,
        );

        expect(resource.url).toBe('https://files.test/res1/rules.pdf');
        expect(resource).not.toHaveProperty('file');
    });

    it('has no url for a record carrying no file', () => {
        expect(resourceMapper.toEntity(aResourcePayload({ file: undefined }), files).url).toBe('');
    });

    it('sends the picked file on the way up, and never the url', () => {
        const file = aPickedFile('map.png');

        expect(resourceMapper.toPayload({ name: 'map.png', step: 'stp1', file, url: 'https://files.test/x' }))
            .toEqual({ name: 'map.png', step: 'stp1', file });
    });
});

describe('pictureOf', () => {
    it('is the url of an image, query string or not', () => {
        expect(pictureOf(aResource({ url: 'https://files.test/map.PNG' }))).toBe('https://files.test/map.PNG');
        expect(pictureOf(aResource({ url: 'https://files.test/map.jpg?token=x' }))).toBe('https://files.test/map.jpg?token=x');
    });

    it('is empty for anything else, or no file at all', () => {
        expect(pictureOf(aResource({ url: 'https://files.test/rules.pdf' }))).toBe('');
        expect(pictureOf(aResource({ url: '' }))).toBe('');
    });
});
