import { LightningElement, api } from 'lwc';

export default class LeadSummaryCard extends LightningElement {
    @api value;

    // Reactive fields assigned from `value` in connectedCallback (no getters).
    hasLead = false;
    leadName = '—';
    company = '—';
    title = '—';
    status = 'Unknown';
    rating;
    hasRating = false;
    ratingClass = 'rating-badge';
    email = '—';
    phone = '—';
    leadSource = '—';
    industry = '—';
    formattedRevenue = '—';
    convertedLabel = 'Open';
    convertedClass = 'status-pill status-open';

    connectedCallback() {
        console.log('LeadSummaryCard connected with value:', this.value);

        const lead = this.parseValue();

        if (this.value && lead && lead.name) {
            this.hasLead = true;
            this.leadName = lead.name || '—';
            this.company = lead.company || '—';
            this.title = lead.title || '—';
            this.status = lead.status || 'Unknown';
            this.rating = lead.rating;
            this.hasRating = !!lead.rating;
            this.ratingClass = this.computeRatingClass(lead.rating);
            this.email = lead.email || '—';
            this.phone = lead.phone || '—';
            this.leadSource = lead.leadSource || '—';
            this.industry = lead.industry || '—';
            this.formattedRevenue = this.computeRevenue(lead.annualRevenue);
            this.convertedLabel = lead.isConverted ? 'Converted' : 'Open';
            this.convertedClass = lead.isConverted
                ? 'status-pill status-converted'
                : 'status-pill status-open';
        } else {
            console.warn('LeadSummaryCard connected with no usable value');
        }
    }

    // Safely resolve the incoming value whether it arrives as an object or a JSON string.
    parseValue() {
        try {
            const raw = this.value;
            if (raw == null) {
                return null;
            }
            if (typeof raw === 'string') {
                const trimmed = raw.trim();
                return trimmed ? JSON.parse(trimmed) : null;
            }
            return typeof raw === 'object' ? raw : null;
        } catch (error) {
            console.error('LeadSummaryCard: unable to parse value', error);
            return null;
        }
    }

    computeRatingClass(rating) {
        const r = (rating || '').toString().toLowerCase();
        const base = 'rating-badge';
        if (r === 'hot') return `${base} rating-hot`;
        if (r === 'warm') return `${base} rating-warm`;
        if (r === 'cold') return `${base} rating-cold`;
        return base;
    }

    computeRevenue(annualRevenue) {
        try {
            if (annualRevenue == null || annualRevenue === '' || Number.isNaN(Number(annualRevenue))) {
                return '—';
            }
            return new Intl.NumberFormat('en-US', {
                style: 'currency',
                currency: 'USD',
                maximumFractionDigits: 0
            }).format(Number(annualRevenue));
        } catch (error) {
            console.error('LeadSummaryCard: unable to format revenue', error);
            return '—';
        }
    }
}