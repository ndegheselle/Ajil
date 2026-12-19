import { columnOf, rangeEndOf, resourcesOf, timingOf, tipsOf } from '@features/activities/models/activity';
import { activityMapper } from '@features/activities/api/activity.mapper';
import { StepKind } from '@features/activities/models/step';
import { ActivityTagType } from '@features/activities/models/tag';
import {
    aFile,
    aFilePayload,
    aMaterialPayload,
    aTip,
    aSafetyInstruction,
    aSafetyInstructionPayload,
    aStep,
    aStepPayload,
    aTag,
    aTagPayload,
    aWorkshopPayload,
    anActivity,
    anActivityPayload,
    fakeFileUrls,
} from '@tests';
import { describe, expect, it } from 'vitest';

const files = fakeFileUrls();

describe('activityMapper', () => {
    it('asks for the records pointing at it, and what they need, so each arrives whole', () => {
        expect(activityMapper.relations).toEqual([
            'activities_steps_via_activity',
            'activities_steps_via_activity.materials',
            'activities_steps_via_activity.materials.material',
            'activities_steps_via_activity.activities_files_via_step',
            'activities_steps_via_activity.tips',
            'activities_steps_via_activity.workshops',
            'activities_materials_via_activity',
            'activities_materials_via_activity.material',
            'activities_workshops_via_activity',
            'activities_workshops_via_activity.materials',
            'activities_workshops_via_activity.materials.material',
            'activities_files_via_activity',
            'tags',
            'safety_instructions',
        ]);
    });

    it('inlines a relation of a relation, down to the file urls under it', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                activities_steps_via_activity: [aStepPayload({
                    id: 'stp1',
                    materials: ['mat1'],
                    expand: {
                        materials: [aMaterialPayload({ name: 'Rope' })],
                        activities_files_via_step: [aFilePayload({ id: 'res1', file: 'rules.pdf' })],
                    },
                })],
            },
        }), files);

        expect(activity.steps[0]!.materials.map(material => material.name)).toEqual(['Rope']);
        expect(activity.steps[0]!.resources[0]!.url).toBe('https://files.test/res1/rules.pdf');
    });

    it('inlines the materials and the workshops, and the materials a workshop recalls', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                activities_materials_via_activity: [aMaterialPayload({ name: 'Rope', quantity: 'one per team' })],
                activities_workshops_via_activity: [aWorkshopPayload({
                    name: 'Knots',
                    expand: { materials: [aMaterialPayload({ name: 'Rope' })] },
                })],
            },
        }), files);

        expect(activity.materials.map(material => material.quantity)).toEqual(['one per team']);
        expect(activity.workshops[0]!.materials.map(material => material.name)).toEqual(['Rope']);
    });

    it('reads the steps in their order, and the materials, stations and files by name', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                activities_steps_via_activity: [
                    aStepPayload({ id: 'second', order: 1 }),
                    aStepPayload({
                        id: 'first',
                        order: 0,
                        expand: { activities_files_via_step: [aFilePayload({ name: 'Map' }), aFilePayload({ name: 'Clues' })] },
                    }),
                ],
                activities_materials_via_activity: [aMaterialPayload({ name: 'Rope' }), aMaterialPayload({ name: 'Chalk' })],
                activities_workshops_via_activity: [aWorkshopPayload({ name: 'Knots' }), aWorkshopPayload({ name: 'Archery' })],
            },
        }), files);

        expect(activity.steps.map(step => step.id)).toEqual(['first', 'second']);
        expect(activity.steps[0]!.resources.map(resource => resource.name)).toEqual(['Clues', 'Map']);
        expect(activity.materials.map(material => material.name)).toEqual(['Chalk', 'Rope']);
        expect(activity.workshops.map(workshop => workshop.name)).toEqual(['Archery', 'Knots']);
    });

    it('keeps as its documents the files naming no step', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                activities_files_via_activity: [
                    aFilePayload({ name: 'Score sheet', step: 'stp1' }),
                    aFilePayload({ name: 'Map', step: '' }),
                ],
            },
        }), files);

        expect(activity.documents.map(document => document.name)).toEqual(['Map']);
    });

    it('groups the columns by family', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            format: 'WORKSHOP',
            age_min: 3,
            age_max: 6,
            recommended_hosts_numbers: 2,
            indoor: true,
            seasons: ['SUMMER'],
            visual_brief: 'Children in a circle',
        }), files);

        expect(activity.classification.format).toBe('WORKSHOP');
        expect(activity.audience).toMatchObject({ ageMin: 3, ageMax: 6 });
        expect(activity.supervision).toMatchObject({ hostsRequired: 2 });
        expect(activity.place).toMatchObject({ indoor: true, outdoor: false, seasons: ['SUMMER'] });
        expect(activity.visualBrief).toBe('Children in a circle');
        expect(activity).not.toHaveProperty('age_min');
    });

    it('reads a stored cover as its url, and writes back the file name, never the url', () => {
        const activity = activityMapper.toEntity(anActivityPayload({ id: 'act1', visual: 'cover.png' as never }), files);

        expect(activity.visualUrl).toBe('https://files.test/act1/cover.png');
        expect(activityMapper.toPayload(activity)).toMatchObject({ visual: 'cover.png' });
        expect(activityMapper.toPayload(activity)).not.toHaveProperty('visualUrl');
    });

    it('reads no cover as no url', () => {
        expect(activityMapper.toEntity(anActivityPayload({ visual: '' as never }), files).visualUrl).toBe('');
    });

    it('reads each tag into the family of its kind', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                tags: [
                    aTagPayload({ id: 'goal', type: ActivityTagType.GOAL }),
                    aTagPayload({ id: 'theme', type: ActivityTagType.THEME }),
                    aTagPayload({ id: 'universe', type: ActivityTagType.IMAGINARY }),
                ],
            },
        }), files);

        expect(activity.classification.themes.map(tag => tag.id)).toEqual(['theme']);
        expect(activity.imaginary.universes.map(tag => tag.id)).toEqual(['universe']);
        expect(activity.pedagogy.goals.map(tag => tag.id)).toEqual(['goal']);
        expect(activity.classification.themes[0]).not.toHaveProperty('expand');
    });

    it('reads the safety instructions into the safety family', () => {
        const activity = activityMapper.toEntity(anActivityPayload({
            expand: {
                safety_instructions: [aSafetyInstructionPayload({ id: 'fire' })],
            },
        }), files);

        expect(activity.safety.instructions.map(instruction => instruction.id)).toEqual(['fire']);
        expect(activity.safety.instructions[0]).not.toHaveProperty('expand');
    });

    it('reads a relation the request did not expand as empty', () => {
        const activity = activityMapper.toEntity(
            anActivityPayload({
                tags: ['tag1'], safety_instructions: ['sfi1'],
            }),
            files,
        );

        expect(activity.steps).toEqual([]);
        expect(activity.materials).toEqual([]);
        expect(activity.workshops).toEqual([]);
        expect(activity.classification.themes).toEqual([]);
        expect(activity.safety.instructions).toEqual([]);
        expect(activity).not.toHaveProperty('expand');
    });

    it('flattens the families back into columns', () => {
        const payload = activityMapper.toPayload(anActivity({
            audience: { ageMin: 3, ageMax: 6, participantsMin: 4, participantsMax: 12, childrenPace: 'CALM' },
            place: { indoor: false, outdoor: true, seasons: ['SUMMER'] },
        }));

        expect(payload).toMatchObject({
            age_min: 3,
            age_max: 6,
            participants_min: 4,
            participants_max: 12,
            children_pace: 'CALM',
            outdoor: true,
            seasons: ['SUMMER'],
        });
        expect(payload).not.toHaveProperty('audience');
        expect(payload).not.toHaveProperty('place');
    });

    it('reads an unset choice as null, and writes it back as the empty string that clears it', () => {
        const activity = activityMapper.toEntity(anActivityPayload({ children_pace: 'CALM' }), files);

        expect(activity.classification.format).toBeNull();
        expect(activity.audience.childrenPace).toBe('CALM');

        // Not undefined: a key left out of an update leaves the stored choice in place.
        activity.audience.childrenPace = null;
        expect(activityMapper.toPayload(activity)).toMatchObject({ format: '', children_pace: '' });
    });

    it('writes relations as ids — saving an activity links its tags, it does not save them', () => {
        const payload = activityMapper.toPayload(anActivity({
            steps: [aStep({ id: 'stp1' })],
            classification: { format: null, themes: [aTag({ id: 'tag1' })] },
            imaginary: { rule: null, universes: [aTag({ id: 'tag2' })] },
            pedagogy: { goals: [aTag({ id: 'tag3' })] },
            safety: { instructions: [aSafetyInstruction({ id: 'sfi1' })] },
        }));

        expect(payload).not.toHaveProperty('steps');
        expect(payload.tags).toEqual(['tag1', 'tag2', 'tag3']);
        expect(payload.safety_instructions).toEqual(['sfi1']);
    });

    it('leaves out what the caller did not mention, so an update stays partial', () => {
        expect(activityMapper.toPayload({ state: 'PUBLISHED' })).toEqual({ state: 'PUBLISHED' });
    });

    it('writes the tags only with the three families sharing them, so one alone unlinks none of the others', () => {
        const payload = activityMapper.toPayload({ classification: { format: null, themes: [aTag({ id: 'tag1' })] } });

        expect(payload).not.toHaveProperty('tags');
    });

    it("writes a family's links with the family, and leaves the other families' alone", () => {
        const payload = activityMapper.toPayload({
            safety: { instructions: [aSafetyInstruction({ id: 'sfi1' })] },
        });

        expect(payload).toEqual({ safety_instructions: ['sfi1'] });
    });
});

describe('tipsOf', () => {
    it('gives each tip once, in the order the steps first give it', () => {
        const visible = aTip({ id: 'visible' });
        const teams = aTip({ id: 'teams' });
        const activity = anActivity({
            steps: [aStep({ tips: [visible] }), aStep({ tips: [teams, { ...visible }] })],
        });

        const tips = tipsOf(activity);

        expect(tips.map(tip => tip.id)).toEqual(['visible', 'teams']);
    });
});

describe('resourcesOf', () => {
    it('gathers the files attached to the steps, deduplicated by id', () => {
        const sheet = aFile({ name: 'Rules' });
        const activity = anActivity({
            steps: [aStep({ resources: [sheet] }), aStep({ resources: [{ ...sheet }] })],
        });

        expect(resourcesOf(activity)).toHaveLength(1);
    });

    it('is empty for an activity that has not loaded yet', () => {
        expect(resourcesOf(null)).toEqual([]);
    });
});

describe('timingOf', () => {
    it('counts the steps preparing the game as preparation, and every other as play', () => {
        const activity = anActivity({
            steps: [
                aStep({ kind: StepKind.PREPARE, duration: 10 }),
                aStep({ kind: StepKind.CUSTOM, duration: 5 }),
                aStep({ kind: StepKind.CUSTOM, duration: 20 }),
                aStep({ kind: StepKind.CONCLUSION, duration: 5 }),
            ],
        });

        expect(timingOf(activity)).toEqual({ preparation: 10, play: 30, total: 40 });
    });

    it('counts a step with no duration as nothing', () => {
        expect(timingOf(anActivity({ steps: [aStep({ duration: 0 })] }))).toEqual({ preparation: 0, play: 0, total: 0 });
        expect(timingOf(null)).toEqual({ preparation: 0, play: 0, total: 0 });
    });
});

describe('rangeEndOf', () => {
    it('reads a stored 0 as unset, which is what PocketBase stores for an empty number', () => {
        // Otherwise a new activity's ageMax of 0 would pin the upper thumb to the floor.
        expect(rangeEndOf(0)).toBeNull();
        expect(rangeEndOf(undefined)).toBeNull();
        expect(rangeEndOf(6)).toBe(6);
    });

    it('stores an unset end as 0, and a set one as it is', () => {
        expect(columnOf(null)).toBe(0);
        expect(columnOf(6)).toBe(6);
    });
});
