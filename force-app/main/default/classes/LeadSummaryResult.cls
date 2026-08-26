/**
 * Output wrapper for the Get Lead Summary service agent action.
 * Map the `summary` output parameter to the custom Lightning type
 * `leadSummary` in the agent action's Output Rendering.
 */
@JsonAccess(serializable='always' deserializable='always')
global class LeadSummaryResult {
    @InvocableVariable(label='Lead Summary' description='The lead summary card')
    global LeadSummary summary;
}