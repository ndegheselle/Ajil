import { isFilterGroup, type Filter } from '@chapelure/core';
import { ActivityState, SUMMARY_MAX_LENGTH, type ActivityData } from '@features/activities/models/activity';
import {
    activityWrites,
    buildAuthoredFilters,
    checkPublication,
    putById,
    saveErrors,
    stateTransition,
    type ActivityWrite,
} from '@features/activities-authoring/models/activity.edit';
import { NO_CATALOGUE_EDITS } from '@features/activities-authoring/models/material.edit';
import { aCatalogueMaterial, aFile, aMaterial, anActivity, aPickedFile, aStep, aWorkshop } from '@tests';
import { describe, expect, it } from 'vitest';

/** The filters of the group, which is all this query ever builds — no nesting. */
function filtersOf(group: ReturnType<typeof buildAuthoredFilters>): Filter<ActivityData>[] {
    return group.filters.filter((f): f is Filter<ActivityData> => !isFilterGroup(f));
}

function valueOf(group: ReturnType<typeof buildAuthoredFilters>, key: keyof ActivityData) {
    return filtersOf(group).find(f => f.key === key)?.value;
}

describe('stateTransition', () => {
    it('offers to publish a draft', () => {
        const { to, label } = stateTransition(ActivityState.DRAFT);

        expect(to).toBe(ActivityState.PUBLISHED);
        expect(label).toBe('activities.authoring.publish');
    });

    it('offers to take a published activity back to draft', () => {
        const { to, label } = stateTransition(ActivityState.PUBLISHED);

        expect(to).toBe(ActivityState.DRAFT);
        expect(label).toBe('activities.authoring.unpublish');
    });

    it('offers the forward move for any state that is not published', () => {
        // The button should stay publishable for a state the enum grows later, rather than
        // falling through to one that undoes something.
        const { to } = stateTransition('ARCHIVED' as ActivityData['state']);

        expect(to).toBe(ActivityState.PUBLISHED);
    });
});

describe('checkPublication', () => {
    it('refuses a summary over the limit, and accepts one at the limit', () => {
        const atLimit = checkPublication({ summary: 'a'.repeat(SUMMARY_MAX_LENGTH) });
        const over = checkPublication({ summary: 'a'.repeat(SUMMARY_MAX_LENGTH + 1) });

        expect(atLimit).toEqual({ refusal: null, warning: null });
        expect(over.refusal).toBe('activities.authoring.publication.summaryTooLong');
    });

    it('warns about a blank summary without refusing it', () => {
        expect(checkPublication({ summary: '  \n ' })).toEqual({
            refusal: null,
            warning: 'activities.authoring.publication.summaryEmpty',
        });
    });
});

describe('buildAuthoredFilters', () => {
    it('drops the state filter on the "all" tab, so it takes the same path as a chosen one', () => {
        const group = buildAuthoredFilters(null);

        expect(filtersOf(group)).toEqual([]);
    });

    it('narrows to one state when a tab is picked', () => {
        const group = buildAuthoredFilters(ActivityState.DRAFT);

        expect(valueOf(group, 'state')).toBe(ActivityState.DRAFT);
    });
});

describe('putById', () => {
    it('replaces the record sharing the id, in place, and adds one it does not hold at the end', () => {
        const first = aStep({ id: 'stp-1', title: 'Before' });
        const second = aStep({ id: 'stp-2' });
        const edited = { ...first, title: 'After' };
        const added = aStep({ id: 'stp-3' });

        expect(putById([first, second], edited)).toEqual([edited, second]);
        expect(putById([first, second], added)).toEqual([first, second, added]);
    });
});

// A save is one batch, and the backend runs it in order: a write may only point at records that
// exist by then, and a delete must not leave `activities.steps` cascading onto the activity.

/** Each write as `kind record`, which is enough to read an order off. */
function summary(writes: ActivityWrite[]): string[] {
    return writes.map(write => `${write.kind} ${write.record}`);
}

/** Where the first write matching `predicate` sits, so two of them can be ordered. */
function position(writes: ActivityWrite[], predicate: (write: ActivityWrite) => boolean): number {
    const index = writes.findIndex(predicate);
    if (index === -1) throw new Error('no such write');
    return index;
}

const removing = (record: string, id: string) =>
    (write: ActivityWrite) => write.kind === 'remove' && write.record === record && write.id === id;

describe('activityWrites', () => {
    describe('a new activity', () => {
        it('is created first, before every record pointing at it', () => {
            const link = aMaterial({ id: 'amt-1', activity: 'act-1' });
            const step = aStep({ id: 'stp-1', activity: 'act-1', materials: [link] });
            const workshop = aWorkshop({ id: 'wks-1', activity: 'act-1' });
            const activity = anActivity({ id: 'act-1', materials: [link], steps: [step], workshops: [workshop] });

            const writes = activityWrites(null, activity);

            expect(summary(writes)).toEqual([
                'create activity',
                'create material',
                'create workshop',
                'create step',
                'update activity',
            ]);
            expect(writes[3]).toMatchObject({ data: { id: 'stp-1', activity: 'act-1', order: 0 } });
        });

        it('creates a station before a step naming it', () => {
            const workshop = aWorkshop({ id: 'wks-1' });
            const step = aStep({ id: 'stp-1', workshops: [workshop] });

            const writes = activityWrites(null, anActivity({ steps: [step], workshops: [workshop] }));

            expect(summary(writes)).toEqual(['create activity', 'create workshop', 'create step', 'update activity']);
        });

        it('creates a file once the step it points at exists, naming the step and the activity', () => {
            const picked = aFile({ id: 'fil-1', activity: '', step: '', file: aPickedFile() });
            const step = aStep({ id: 'stp-1', resources: [picked] });

            const writes = activityWrites(null, anActivity({ id: 'act-1', steps: [step] }));

            expect(summary(writes)).toEqual(['create activity', 'create step', 'create file', 'update activity']);
            expect(writes[2]).toMatchObject({ data: { id: 'fil-1', activity: 'act-1', step: 'stp-1' } });
        });

        it('creates a document as a file of the activity naming no step', () => {
            const picked = aFile({ id: 'fil-1', activity: '', step: 'stale', file: aPickedFile('map.pdf', 'application/pdf') });

            const writes = activityWrites(null, anActivity({ id: 'act-1', documents: [picked] }));

            expect(summary(writes)).toEqual(['create activity', 'create file', 'update activity']);
            expect(writes[1]).toMatchObject({ data: { id: 'fil-1', activity: 'act-1', step: '' } });
        });

        it('carries a cover on its update', () => {
            const cover = aPickedFile();

            const writes = activityWrites(null, anActivity(), NO_CATALOGUE_EDITS, cover);

            expect(writes.at(-1)).toMatchObject({ record: 'activity', kind: 'update', visual: cover });
        });
    });

    describe('an activity already saved', () => {
        it('writes the activity alone when nothing under it changed', () => {
            const activity = anActivity({ materials: [aMaterial()], steps: [aStep()], workshops: [aWorkshop()] });

            expect(summary(activityWrites(activity, structuredClone(activity)))).toEqual(['update activity']);
        });

        it('updates what changed, and only that', () => {
            const kept = aStep({ id: 'stp-1' });
            const changed = aStep({ id: 'stp-2', title: 'Before' });
            const original = anActivity({ steps: [kept, changed] });
            const edited = { ...structuredClone(original), steps: [kept, { ...changed, title: 'After' }] };

            const writes = activityWrites(original, edited);

            expect(summary(writes)).toEqual(['update step', 'update activity']);
            expect(writes[0]).toMatchObject({ id: 'stp-2', data: { title: 'After' } });
        });

        it('uploads a file picked for an existing step, and leaves the step alone', () => {
            const step = aStep({ id: 'stp-1', resources: [aFile({ id: 'fil-1' })] });
            const original = anActivity({ steps: [step] });
            const picked = aFile({ id: 'fil-2', file: aPickedFile() });
            const edited = { ...original, steps: [{ ...step, resources: [...step.resources, picked] }] };

            const writes = activityWrites(original, edited);

            expect(summary(writes)).toEqual(['create file', 'update activity']);
            expect(writes[0]).toMatchObject({ data: { id: 'fil-2' } });
        });

        it('renames a stored file', () => {
            const step = aStep({ id: 'stp-1', resources: [aFile({ id: 'fil-1', name: 'Map' })] });
            const original = anActivity({ steps: [step] });
            const edited = { ...original, steps: [{ ...step, resources: [{ ...step.resources[0]!, name: 'Plan' }] }] };

            const writes = activityWrites(original, edited);

            expect(summary(writes)).toEqual(['update file', 'update activity']);
            expect(writes[0]).toMatchObject({ id: 'fil-1', data: { name: 'Plan' } });
        });

        it('deletes a file dropped from a step that stays', () => {
            const step = aStep({ id: 'stp-1', resources: [aFile({ id: 'fil-1' })] });
            const original = anActivity({ steps: [step] });

            const writes = activityWrites(original, { ...original, steps: [{ ...step, resources: [] }] });

            expect(summary(writes)).toEqual(['update activity', 'remove file']);
        });

        it('deletes a dropped step alone: its files go with it, and deleting them too would fail the batch', () => {
            const step = aStep({ id: 'stp-1', resources: [aFile({ id: 'fil-1' })] });
            const original = anActivity({ steps: [step] });

            const writes = activityWrites(original, { ...original, steps: [] });

            expect(summary(writes)).toEqual(['update activity', 'remove step']);
        });

        it('gives each step its place as its order, so a step placed before others moves them down', () => {
            const first = aStep({ id: 'stp-1', order: 0 });
            const second = aStep({ id: 'stp-2', order: 1 });
            const original = anActivity({ steps: [first, second] });
            const placed = aStep({ id: 'stp-0' });

            const writes = activityWrites(original, { ...original, steps: [placed, first, second] });

            const stepWrites = writes.filter(write => write.record === 'step' && write.kind !== 'remove');
            expect(stepWrites.map(write => [write.kind, 'data' in write ? write.data : null])).toEqual([
                ['create', expect.objectContaining({ id: 'stp-0', order: 0 })],
                ['update', expect.objectContaining({ id: 'stp-1', order: 1 })],
                ['update', expect.objectContaining({ id: 'stp-2', order: 2 })],
            ]);
        });

        it('deletes a material link after every step and workshop has let go of it', () => {
            const link = aMaterial({ id: 'amt-1' });
            const step = aStep({ id: 'stp-1', materials: [link] });
            const workshop = aWorkshop({ id: 'wks-1', materials: [link] });
            const original = anActivity({ materials: [link], steps: [step], workshops: [workshop] });
            const edited = {
                ...original,
                materials: [],
                steps: [{ ...step, materials: [] }],
                workshops: [{ ...workshop, materials: [] }],
            };

            const writes = activityWrites(original, edited);

            const unlinked = Math.max(
                position(writes, write => write.kind === 'update' && write.record === 'step'),
                position(writes, write => write.kind === 'update' && write.record === 'workshop'),
                position(writes, write => write.kind === 'update' && write.record === 'activity'),
            );
            expect(position(writes, removing('material', 'amt-1'))).toBeGreaterThan(unlinked);
        });

        it('deletes a removed document', () => {
            const document = aFile({ id: 'fil-1' });
            const original = anActivity({ documents: [document] });

            const writes = activityWrites(original, { ...original, documents: [] });

            expect(summary(writes)).toEqual(['update activity', 'remove file']);
        });

        it('deletes a removed workshop', () => {
            const workshop = aWorkshop({ id: 'wks-1' });
            const original = anActivity({ workshops: [workshop] });

            const writes = activityWrites(original, { ...original, workshops: [] });

            expect(writes.some(removing('workshop', 'wks-1'))).toBe(true);
        });
    });

    describe('another activity\'s material picked', () => {
        it('is made common, as two activities now use it', () => {
            const compass = aCatalogueMaterial({ id: 'mat-1', name: 'Compass', activity: 'act-2' });
            const link = aMaterial({ id: 'amt-1', material: 'mat-1' });
            const original = anActivity({ id: 'act-1' });

            const writes = activityWrites(original, { ...original, materials: [link] }, { created: [], shared: [compass] });

            expect(writes[0]).toEqual({ record: 'catalogue', kind: 'update', id: 'mat-1', data: { id: 'mat-1', activity: '' } });
        });

        it('is left as it is once nothing links it any more', () => {
            const compass = aCatalogueMaterial({ id: 'mat-1', name: 'Compass', activity: 'act-2' });
            const original = anActivity({ id: 'act-1' });

            expect(summary(activityWrites(original, original, { created: [], shared: [compass] }))).toEqual(['update activity']);
        });
    });

    describe('a name added to the catalogue', () => {
        it('is created before the link pointing at it', () => {
            const rope = aCatalogueMaterial({ id: 'mat-1', name: 'Rope' });
            const link = aMaterial({ id: 'amt-1', material: 'mat-1' });
            const original = anActivity();

            const writes = activityWrites(original, { ...original, materials: [link] }, { created: [rope], shared: [] });

            expect(summary(writes)).toEqual(['create catalogue', 'create material', 'update activity']);
        });

        it('is not created once nothing links it any more', () => {
            // Picked, then taken off again before the save.
            const rope = aCatalogueMaterial({ id: 'mat-1', name: 'Rope' });
            const original = anActivity();

            expect(summary(activityWrites(original, original, { created: [rope], shared: [] }))).toEqual(['update activity']);
        });
    });
});

describe('saveErrors', () => {
    const fields = { title: { code: 'validation_required' } };

    it('keeps the activity\'s own errors on its fields', () => {
        const write: ActivityWrite = { record: 'activity', kind: 'update', id: 'act-1', data: {} };

        expect(saveErrors(write, { name: { code: 'validation_required' } })).toEqual({ name: { code: 'validation_required' } });
    });

    it('puts another record\'s first error under the list holding it', () => {
        const step: ActivityWrite = { record: 'step', kind: 'create', data: aStep() };
        const resource: ActivityWrite = { record: 'file', kind: 'create', data: aFile({ step: 'stp-1' }) };
        const document: ActivityWrite = { record: 'file', kind: 'create', data: aFile({ step: '' }) };
        const catalogue: ActivityWrite = { record: 'catalogue', kind: 'create', data: aCatalogueMaterial() };

        expect(saveErrors(step, fields)).toEqual({ steps: { code: 'validation_required' } });
        expect(saveErrors(resource, fields)).toEqual({ steps: { code: 'validation_required' } });
        expect(saveErrors(document, fields)).toEqual({ documents: { code: 'validation_required' } });
        expect(saveErrors(catalogue, fields)).toEqual({ materials: { code: 'validation_required' } });
    });

    it('passes the errors through when the backend named no write', () => {
        expect(saveErrors(undefined, fields)).toEqual(fields);
    });
});
