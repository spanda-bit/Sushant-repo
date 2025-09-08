import { LightningElement, api, wire } from 'lwc';
import getCurrencyFromCalculation from '@salesforce/apex/EmployerBurdenHelper.getCurrencyFromCalculation';

export default class CurrencyReminderBanner extends LightningElement {
    @api recordId;
    localCurrency;

    @wire(getCurrencyFromCalculation, { calculationId: '$recordId' })
    wiredCurrency({ data, error }) {
        if (data) {
            this.localCurrency = data;
        } else {
            this.localCurrency = 'the professional\'s local currency'; // fallback
            console.error(error);
        }
    }
}