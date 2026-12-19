import type { ActivitiesResponse } from "@/backend/schema.g";
import { emptyIfNull, toEntities, toIds, type EntityMapper } from "@chapelure/core";
import { documentMapper, type ActivityDocumentPayload } from "@features/activities/api/document.mapper";
import { activityMaterialMapper, type ActivityMaterialPayload } from "@features/activities/api/material.mapper";
import { safetyInstructionMapper, type SafetyInstructionPayload } from "@features/activities/api/safety.mapper";
import { stepMapper, type ActivityStepPayload } from "@features/activities/api/step.mapper";
import { tagMapper, type ActivityTagPayload } from "@features/activities/api/tag.mapper";
import { workshopMapper, type ActivityWorkshopPayload } from "@features/activities/api/workshop.mapper";
import type { ActivityData } from "@features/activities/models/activity";
import { ActivityTagType } from "@features/activities/models/tag";

/** An activity as the backend stores it, with what an expanded read carries alongside. */
export type ActivityPayload = ActivitiesResponse<{
    steps?: ActivityStepPayload[];
    materials?: ActivityMaterialPayload[];
    workshops?: ActivityWorkshopPayload[];
    documents?: ActivityDocumentPayload[];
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
        "steps",
        ...stepMapper.relations.map(relation => `steps.${relation}`),
        "materials",
        ...activityMaterialMapper.relations.map(relation => `materials.${relation}`),
        "workshops",
        ...workshopMapper.relations.map(relation => `workshops.${relation}`),
        "documents",
        "tags",
        "safety_instructions",
    ],
    toEntity: (activity, files) => {
        const { expand } = activity;
        const allTags = toEntities(expand?.tags, tagMapper, files);
        const tags = (type: ActivityTagType) => allTags.filter(tag => tag.type === type);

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

            steps: toEntities(expand?.steps, stepMapper, files),
            materials: toEntities(expand?.materials, activityMaterialMapper, files),
            workshops: toEntities(expand?.workshops, workshopMapper, files),
            documents: toEntities(expand?.documents, documentMapper, files),
        };
    },
    toPayload: (activity) => {
        const {
            visualUrl: _url, visualBrief, sourceId,
            classification, imaginary, audience, supervision, place, safety, pedagogy,
            steps, materials, workshops, documents,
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
            ...(steps && { steps: toIds(steps) }),
            ...(materials && { materials: toIds(materials) }),
            ...(workshops && { workshops: toIds(workshops) }),
            ...(documents && { documents: toIds(documents) }),
        };
    },
};
