import { MaterialCategory, MaterialManagement, type MaterialData } from '@features/activities/models/material';
import { useMaterialsEditList } from '@features/catalogue-authoring/composables/useMaterialsEditList';
import type { ActivityChoice } from '@features/catalogue-authoring/models/catalogue.edit';
import { aCatalogueMaterial, fakeCrud, withSetup } from '@tests';
import { flushPromises } from '@vue/test-utils';
import { beforeEach, describe, expect, it, vi } from 'vitest';

// A rename is written as its field is left, and a category or management mode as it is picked, so a refused write
// has to put the row back: nothing else would, and the list would go on showing what the
// catalogue does not hold.

const materials = fakeCrud<MaterialData>();
const activities = fakeCrud<ActivityChoice>();
vi.mock('@features/catalogue-authoring/api/materials.api', () => ({
    get materialsApi() { return materials; },
    get activityChoicesApi() { return activities; },
}));

async function setup() {
    const [subject] = withSetup(() => useMaterialsEditList());
    await flushPromises();
    return subject;
}

beforeEach(() => {
    vi.restoreAllMocks();
    materials.items = [aCatalogueMaterial({ id: 'mat-1', name: 'Rope' })];
});

describe('renameMaterial', () => {
    it('writes the new name', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;

        rope!.name = '  Long rope ';
        await subject.renameMaterial(rope!.id, rope!.name);

        expect(materials.items[0]!.name).toBe('Long rope');
        expect(rope!.name).toBe('Long rope');
    });

    it('puts the saved name back when the backend refuses the new one', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        materials.failNextWith({ name: { code: 'validation_not_unique' } });

        rope!.name = 'Chalk';
        await subject.renameMaterial(rope!.id, rope!.name);

        expect(rope!.name).toBe('Rope');
    });

    it('goes back to the last name saved, not the one first read', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;

        rope!.name = 'Long rope';
        await subject.renameMaterial(rope!.id, rope!.name);
        materials.failNextWith({ name: { code: 'validation_not_unique' } });
        rope!.name = 'Chalk';
        await subject.renameMaterial(rope!.id, rope!.name);

        expect(rope!.name).toBe('Long rope');
    });

    it('writes nothing for a blank field, and shows the saved name again', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        const write = vi.spyOn(materials, 'update');

        rope!.name = '   ';
        await subject.renameMaterial(rope!.id, rope!.name);

        expect(write).not.toHaveBeenCalled();
        expect(rope!.name).toBe('Rope');
    });
});

describe('changeChoice', () => {
    it('writes the category picked', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;

        await subject.changeChoice(rope!.id, 'category', MaterialCategory.SPORT);

        expect(materials.items[0]!.category).toBe(MaterialCategory.SPORT);
    });

    it('writes none when the category is taken off', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        await subject.changeChoice(rope!.id, 'category', MaterialCategory.SPORT);

        await subject.changeChoice(rope!.id, 'category', null);

        expect(materials.items[0]!.category).toBeNull();
    });

    it('puts the saved category back when the backend refuses the new one', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        await subject.changeChoice(rope!.id, 'category', MaterialCategory.SPORT);
        materials.failNextWith({ category: { code: 'validation_invalid_value' } });

        await subject.changeChoice(rope!.id, 'category', MaterialCategory.KITCHEN);

        expect(rope!.category).toBe(MaterialCategory.SPORT);
    });

    it('puts back only the management mode when the backend refuses it, keeping the category', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        await subject.changeChoice(rope!.id, 'category', MaterialCategory.SPORT);
        materials.failNextWith({ management: { code: 'validation_invalid_value' } });

        await subject.changeChoice(rope!.id, 'management', MaterialManagement.REUSABLE);

        expect(rope).toMatchObject({ category: MaterialCategory.SPORT, management: null });
    });

    it('gives a material to an activity, and makes it common again', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;

        await subject.changeChoice(rope!.id, 'activity', 'act-1');
        expect(materials.items[0]!.activity).toBe('act-1');

        await subject.changeChoice(rope!.id, 'activity', '');
        expect(materials.items[0]!.activity).toBe('');
    });

    it('keeps the category when the name is renamed', async () => {
        const subject = await setup();
        const [rope] = subject.paginated.value.items;
        await subject.changeChoice(rope!.id, 'category', MaterialCategory.SPORT);

        rope!.name = 'Long rope';
        await subject.renameMaterial(rope!.id, rope!.name);

        expect(materials.items[0]).toMatchObject({ name: 'Long rope', category: MaterialCategory.SPORT });
    });
});
