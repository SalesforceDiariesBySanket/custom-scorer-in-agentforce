/**
 * Service Agent action: Get Lead Summary.
 *
 * Looks up a Lead by name and returns a rich LeadSummary that the custom
 * Lightning type `leadSummary` renders as a card in the Enhanced Web Chat UI.
 */
@JsonAccess(serializable='always' deserializable='always')
global class LeadSummaryAction {
    @InvocableMethod(
        label='Get Lead Summary'
        description='Returns a rich summary card for a given lead by leadname, minRevenue and status'
    )
    global static List<LeadSummaryResult> getLeadSummary(List<LeadSummaryRequest> requests) {
        List<LeadSummaryResult> results = new List<LeadSummaryResult>();
        system.debug('LeadSummaryAction.getLeadSummary: requests=' + requests);
        LeadSummaryRequest req = requests[0];
        LeadSummaryResult result = new LeadSummaryResult();
        system.debug('LeadSummaryAction.getLeadSummary: req.filters=' + req.filters);
        String search = '%' + (req.filters == null ? '' : req.filters.leadName.trim()) + '%';

        // Read optional filters captured by the leadFilter input form.
        Boolean hasMinRev = (req.filters != null && req.filters.minRevenue != null && req.filters.minRevenue > 0);
        Double minRev = hasMinRev ? req.filters.minRevenue : 0;
        String status = (req.filters != null) ? req.filters.status : null;
        Boolean anyStatus = (String.isBlank(status) || status == 'Any');

        // Build the WHERE clause with bind variables (safe from SOQL injection).
        String whereClause = 'Name LIKE :search AND IsConverted = false';
        if (hasMinRev) {
            whereClause += ' AND AnnualRevenue >= :minRev';
        }
        if (!anyStatus) {
            whereClause += ' AND Status = :status';
        }

        String soql =
            'SELECT Name, Company, Title, Status, Rating, Email, Phone, ' +
            'LeadSource, Industry, AnnualRevenue, IsConverted ' +
            'FROM Lead WHERE ' + whereClause +
            ' ORDER BY AnnualRevenue DESC NULLS LAST, LastModifiedDate DESC LIMIT 1';
        system.debug('LeadSummaryAction.getLeadSummary: soql=' + soql);
        List<Lead> leads = Database.query(soql);

        if (!leads.isEmpty()) {
            Lead ld = leads[0];
            LeadSummary summary = new LeadSummary();
            summary.name = ld.Name;
            summary.company = ld.Company;
            summary.title = ld.Title;
            summary.status = ld.Status;
            summary.rating = ld.Rating;
            summary.email = ld.Email;
            summary.phone = ld.Phone;
            summary.leadSource = ld.LeadSource;
            summary.industry = ld.Industry;
            summary.annualRevenue = (ld.AnnualRevenue != null) ? ld.AnnualRevenue.doubleValue() : null;
            summary.isConverted = ld.IsConverted;
            result.summary = summary;
        }

        results.add(result);

        return results;
    }
}