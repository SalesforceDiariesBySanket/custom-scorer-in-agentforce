/**
 * Data structure returned to the service agent action and rendered by the
 * Custom Lightning Type `leadSummary`.
 */
@JsonAccess(serializable='always' deserializable='always')
global class LeadSummary {
    @AuraEnabled global String name;
    @AuraEnabled global String company;
    @AuraEnabled global String title;
    @AuraEnabled global String status;
    @AuraEnabled global String rating;
    @AuraEnabled global String email;
    @AuraEnabled global String phone;
    @AuraEnabled global String leadSource;
    @AuraEnabled global String industry;
    @AuraEnabled global Double annualRevenue;
    @AuraEnabled global Boolean isConverted;
}