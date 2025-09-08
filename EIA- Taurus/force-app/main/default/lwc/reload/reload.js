import { LightningElement, wire, api } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { subscribe, unsubscribe, onError } from "lightning/empApi";
import CALCULATION_IN_PROGRESS from '@salesforce/schema/SBQQ__Quote__c.Calculation_In_Progress__c';
export default class Reload extends LightningElement {
    inprogress = false;
    @api recordId;    
    headerContent;
    displayerror = false;
    message;
   
    @wire(getRecord, { recordId: '$recordId', fields: [CALCULATION_IN_PROGRESS] })
    wiredData(value) {
        if (value.data) {
            const calculationInProgress = getFieldValue(value.data, CALCULATION_IN_PROGRESS);
            if (calculationInProgress) {
                this.headerContent = 'Creating Lines';
                this.inprogress = true;
            }
        }      
    };

    reload() {
        window.location.reload();
    }

    connectedCallback() {
        // Configure default error handler for the EMP API
        onError((error) => {
            /*this.dispatchEvent(
                new ShowToastEvent({
                variant: "error",
                title: "EMP API Error",
                message: "Check your browser's developer console for mode details."
                })
            );*/
            console.log("EMP API error reported by server: ", JSON.stringify(error));
        });
        // Subscribe to our notification platform event with the EMP API
        // listen to all new events
        // and handle them with handleNotificationEvent
        this.subscription = subscribe(
        "/event/CPQBundleCreationEvent__e",
        -1,
            (event) => { 
                if ((event.data.payload.Source__c.includes(this.recordId) && event.data.payload.Source__c.includes('QuoteCalculator')) ||
                !event.data.payload.Source__c.includes('QuoteCalculator')) {
                    return this.handleNotificationEvent(event)
                }
                else
                    return null;
            }
        );
        /* Display a toast to inform the user that we're ready to receive notifications
        this.dispatchEvent(
        new ShowToastEvent({
            variant: "success",
            title: "Ready to receive notifications"
        })
        );*/
    }

    handleNotificationEvent(event) {
        // Parse event data
        this.message = event.data.payload.Message__c;
        const status = event.data.payload.Status__c;
        const source = event.data.payload.Source__c;
        console.log('evnt '+event.data.payload.Status__c);

        // Show notification message as a toast
        if (status === 'Completed' && source === 'BatchProductAdder') {
            this.headerContent = this.message;
        }
        else if (status === 'Completed' && source === 'CPQBundleCreationBatch') {
            this.headerContent = this.message;
        }
        else if (status === 'Completed' && source.includes('QuoteCalculator')) {
            this.inprogress = false;
            this.reload();
        }
        else if (status === 'Failed' && source.includes('QuoteCalculator')) {
            this.inprogress = false;
            this.displayerror = true;
            this.message += ' Please try recalculating Quote by clicking on Edit Lines -> Calculate -> Save';
        }
        else if (status === 'Failed' && !source.includes('QuoteCalculator')) {
            this.inprogress = false;
            this.displayerror = true;
            this.message += ' Please Contact your Administrator';

        }
    }
    disconnectedCallback() {
        // Unsubscribe from EMP API
        unsubscribe(this.subscription);
    }
    hideModalBox() {
        this.displayerror = false;
    }
}