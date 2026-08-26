/**
 * Complex input captured by the custom Lightning type `leadFilter` and its
 * input LWC (`leadFilterForm`). Rendered as a form in the Agentforce Service
 * agent (Enhanced Web Chat) via editor.json.
 */
@JsonAccess(serializable='always' deserializable='always')
global class LeadFilter {
    @AuraEnabled global String leadName;
    @AuraEnabled global Double minRevenue;
    @AuraEnabled global String status;
}