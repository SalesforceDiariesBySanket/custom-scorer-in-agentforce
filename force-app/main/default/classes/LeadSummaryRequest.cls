/**
 * Input wrapper for the Get Lead Summary service agent action.
 */
@JsonAccess(serializable='always' deserializable='always')
global class LeadSummaryRequest {
    @InvocableVariable(label='Filters' description='leadName and minimum annual revenue and lead status')
    global LeadFilter filters;
}