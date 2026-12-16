import { withoutWorkshop } from '@features/activities-authoring/models/workshop.edit';
import { aStep, aWorkshop, anActivity } from '@tests';
import { describe, expect, it } from 'vitest';

describe('withoutWorkshop', () => {
    it('takes a removed station off the activity and off every step naming it', () => {
        // A station never saved has no record: a step still naming it would make the save refuse.
        const laboratory = aWorkshop({ id: 'wks1' });
        const market = aWorkshop({ id: 'wks2' });
        const activity = anActivity({
            workshops: [laboratory, market],
            steps: [aStep({ workshops: [{ ...laboratory }, { ...market }] })],
        });

        const after = withoutWorkshop(activity, 'wks1');

        expect(after.workshops.map(workshop => workshop.id)).toEqual(['wks2']);
        expect(after.steps[0]!.workshops.map(workshop => workshop.id)).toEqual(['wks2']);
    });
});
