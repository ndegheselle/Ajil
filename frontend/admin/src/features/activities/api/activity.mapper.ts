import type { ActivitiesResponse } from "@/backend/schema.g";
import { emptyIfNull, toEntities, toIds, type EntityMapper } from "@chapelure/core";
import { fileMapper, type ActivityFilePayload } from "@features/activities/api/file.mapper";
import { activityMaterialMapper, type ActivityMaterialPayload } from "@features/activities/api/material.mapper";
import { safetyInstructionMapper, type SafetyInstructionPayload } from "@features/activities/api/safety.mapper";
import { stepMapper, type ActivityStepPayload } from "@features/activities/api/step.mapper";
import { tagMapper, type ActivityTagPayload } from "@features/activities/api/tag.mapper";
import { workshopMapper, type ActivityWorkshopPayload } from "@features/activities/api/workshop.mapper";
import { byName, type ActivityData } from "@features/activities/models/activity";
import { inStepOrder } from "@features/activities/models/step";
import { ActivityTagType } from "@features/activities/models/tag";

/**
 * An activity as the backend stores it, with what an expanded read carries alongside: its steps,
 * materials, stations and files are the records pointing at it. A step's files come with the
 * step as well: the activity keeps those that name no step, its documents.
 */
export type ActivityPayload = ActivitiesResponse<{
    activities_steps_via_activity?: ActivityStepPayload[];
    activities_materials_via_activity?: ActivityMaterialPayload[];
    activities_workshops_via_activity?: ActivityWorkshopPayload[];
    activities_files_via_activity?: ActivityFilePayload[];
    tags?: ActivityTagPayload[];
    safety_instructions?: SafetyInstructionPayload[];
}>;

/**
 * The columns stay flat and the entity groups them by family (ADR 0015), so this is where the
 * two meet: each family is read out of its columns, and written back into them. One relation
 * holds every tag, and each family takes those of its kind.
 */
export const activityMapper: EntityMapper<ActivityPayload, ActivityData> = {
    relations: [
        "activities_steps_via_activity",
        ...stepMapper.relations.map(relation => `activities_steps_via_activity.${relation}`),
        "activities_materials_via_activity",
        ...activityMaterialMapper.relations.map(relation => `activities_materials_via_activity.${relation}`),
        "activities_workshops_via_activity",
        ...workshopMapper.relations.map(relation => `activities_workshops_via_activity.${relation}`),
        "activities_files_via_activity",
        "tags",
        "safety_instructions",
    ],
    toEntity: (activity, files) => {
        const { expand } = activity;
        const allTags = toEntities(expand?.tags, tagMapper, files);
        const tags = (type: ActivityTagType) => allTags.filter(tag => tag.type === type);
        // A file naming a step is that step's, and read with it.
        const documents = expand?.activities_files_via_activity?.filter(file => !file.step);

        return {
            id: activity.id,
            created: activity.created,
            updated: activity.updated,
            collectionId: activity.collectionId,
            collectionName: activity.collectionName,
            name: activity.name,
            summary: activity.summary ?? "",
            description: activity.description,
            state: activity.state,
            user: activity.user,
            visual: activity.visual,
            visualUrl: activity.visual ? files.getUrl(activity, activity.visual) : "",
            visualBrief: activity.visual_brief,
            notes: activity.notes ?? "",
            sourceId: activity.source_id ?? "",

            classification: {
                format: activity.format || null,
                themes: tags(ActivityTagType.THEME),
            },
            imaginary: {
                rule: activity.imaginary_rule || null,
                universes: tags(ActivityTagType.IMAGINARY),
            },
            audience: {
                ageMin: activity.age_min,
                ageMax: activity.age_max,
                participantsMin: activity.participants_min,
                participantsMax: activity.participants_max,
                childrenPace: activity.children_pace || null,
            },
            supervision: {
                hostsRequired: activity.recommended_hosts_numbers,
            },
            place: {
                indoor: activity.indoor,
                outdoor: activity.outdoor,
                seasons: activity.seasons ?? [],
            },
            safety: {
                instructions: toEntities(expand?.safety_instructions, safetyInstructionMapper, files),
            },
            pedagogy: {
                goals: tags(ActivityTagType.GOAL),
            },

            steps: inStepOrder(toEntities(expand?.activities_steps_via_activity, stepMapper, files)),
            materials: byName(toEntities(expand?.activities_materials_via_activity, activityMaterialMapper, files)),
            workshops: byName(toEntities(expand?.activities_workshops_via_activity, workshopMapper, files)),
            documents: byName(toEntities(documents, fileMapper, files)),
        };
    },
    toPayload: (activity) => {
        const {
            visualUrl: _url, visualBrief, sourceId,
            classification, imaginary, audience, supervision, place, safety, pedagogy,
            // Read from the records pointing at the activity: it writes none of them.
            steps: _steps, materials: _materials, workshops: _workshops, documents: _documents,
            ...columns
        } = activity;

        return {
            ...columns,
            ...(visualBrief !== undefined && { visual_brief: visualBrief }),
            ...(sourceId !== undefined && { source_id: sourceId }),
            ...(classification && { format: emptyIfNull(classification.format) }),
            ...(imaginary && { imaginary_rule: emptyIfNull(imaginary.rule) }),
            // The three families share one relation: written from one alone, it would unlink the
            // tags of the other two.
            ...(classification && imaginary && pedagogy && {
                tags: toIds([...classification.themes, ...imaginary.universes, ...pedagogy.goals]),
            }),
            ...(audience && {
                age_min: audience.ageMin,
                age_max: audience.ageMax,
                participants_min: audience.participantsMin,
                participants_max: audience.participantsMax,
                children_pace: emptyIfNull(audience.childrenPace),
            }),
            ...(supervision && {
                recommended_hosts_numbers: supervision.hostsRequired,
            }),
            ...(place && {
                indoor: place.indoor,
                outdoor: place.outdoor,
                seasons: place.seasons,
            }),
            ...(safety && { safety_instructions: toIds(safety.instructions) }),
        };
    },
};
