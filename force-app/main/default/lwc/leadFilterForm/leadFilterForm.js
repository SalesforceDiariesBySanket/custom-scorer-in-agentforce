import { LightningElement, api } from 'lwc';

export default class LeadFilterForm extends LightningElement {
    _readOnly = false;
    _value;

    @api
    get readOnly() {
        return this._readOnly;
    }
    set readOnly(value) {
        this._readOnly = value;
    }

    @api
    get value() {
        return this._value;
    }
    set value(value) {
        this._value = value;
    }

    minRevenue = '';
    status = 'Any';
    leadName = '';

    statusOptions = [
        { label: 'Any status', value: 'Any' },
        { label: 'Open - Not Contacted', value: 'Open - Not Contacted' },
        { label: 'Working - Contacted', value: 'Working - Contacted' },
        { label: 'Closed - Converted', value: 'Closed - Converted' },
        { label: 'Closed - Not Converted', value: 'Closed - Not Converted' }
    ];

    connectedCallback() {
        if (this._value) {
            this.minRevenue = this._value.minRevenue || '';
            this.status = this._value.status || 'Any';
            this.leadName = this._value.leadName || '';
        }
    }

    handleChange(event) {
        event.stopPropagation();
        const { name, value } = event.target;
        this[name] = value;
        this.dispatchEvent(
            new CustomEvent('valuechange', {
                detail: {
                    value: {
                        leadName: this.leadName || null,
                        minRevenue: this.minRevenue ? Number(this.minRevenue) : null,
                        status: this.status
                    }
                }
            })
        );
    }
}