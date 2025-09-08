import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { CloseActionScreenEvent } from 'lightning/actions';
import DOCUSIGN_URL from '@salesforce/label/c.Partner_Agreement_DocuSign_Link'
import PARTNER_AGREEMENT_DOC_TYPE from '@salesforce/schema/Account.Partner_Agreement_Doc_Type__c';
import ACCOUNT_NAME from '@salesforce/schema/Account.Name';
import REFERRAL_STRUCTURE_PARTNERS from '@salesforce/schema/Account.Referral_Structure_Partners__c';
import PREFERRED_PRICING_VALUE from '@salesforce/schema/Account.Preferred_Pricing_Value__c';
import REFERRAL_FEE_CURRENCY from '@salesforce/schema/Account.Referral_fee_currency__c';


export default class TestAction extends NavigationMixin(LightningElement) {
    @api recordId;
    fields = [REFERRAL_STRUCTURE_PARTNERS, PREFERRED_PRICING_VALUE, PARTNER_AGREEMENT_DOC_TYPE, REFERRAL_FEE_CURRENCY];
    dsUrl = DOCUSIGN_URL;
    foundError = false;

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [ACCOUNT_NAME]
    })
    account;

    get name() {
        return getFieldValue(this.account.data, ACCOUNT_NAME);
    }

    checkFormValid(fields){
        var errorMessage = null;
        this.foundError = false;
        console.log('Referral_Structure_Partners__c: '+fields.Referral_Structure_Partners__c+' Partner_Agreement_Doc_Type__c: '+fields.Partner_Agreement_Doc_Type__c+' Preferred_Pricing_Value__c: '+fields.Preferred_Pricing_Value__c+' Referral_fee_currency__c: '+fields.Referral_fee_currency__c);

        if(fields.Referral_Structure_Partners__c === 'Revenue Share'){
            if(fields.Partner_Agreement_Doc_Type__c === '' || fields.Partner_Agreement_Doc_Type__c === null){
                this.foundError = true;
                errorMessage = 'If you pick Tiered Referral, make sure Partner Agreement Doc Type isn\'t empty.';
            }
            else if( fields.Preferred_Pricing_Value__c !== null && fields.Preferred_Pricing_Value__c !== ''){
                this.foundError = true;
                errorMessage = 'You cannot select Preferred Pricing % Value if the Structure is Tiered Referral';
            }
        } else if(fields.Referral_Structure_Partners__c === 'Preferred Pricing'){
            if(fields.Preferred_Pricing_Value__c === null || fields.Preferred_Pricing_Value__c === ''){
                this.foundError = true;
                errorMessage = 'If you pick Preferred Pricing, make sure Preferred Pricing % Value isn\'t empty.';
            }
            else if(fields.Partner_Agreement_Doc_Type__c !== '' && fields.Partner_Agreement_Doc_Type__c !== null){
                this.foundError = true;
                errorMessage = 'If you choose Preferred Pricing, don\'t fill out Partner Agreement Doc Type.';
            }
        } else if(fields.Referral_Structure_Partners__c === '' || fields.Referral_Structure_Partners__c === null){
            this.foundError = true;
            errorMessage = 'Partners Referral Structure cannot be blank.';
        }

        if(!this.foundError && (fields.Referral_fee_currency__c === '' || fields.Referral_fee_currency__c === null)){
            this.foundError = true;
            errorMessage = 'Referral fee currency cannot be blank.';
        }
        return errorMessage;
    }

    formOnLoadHandler(event){
        const record = event.detail.records[this.recordId];
        var fields = {  Referral_Structure_Partners__c : record.fields['Referral_Structure_Partners__c'].value,
                    Partner_Agreement_Doc_Type__c : record.fields['Partner_Agreement_Doc_Type__c'].value,
                    Preferred_Pricing_Value__c : record.fields['Preferred_Pricing_Value__c'].value,
                    Referral_fee_currency__c : record.fields['Referral_fee_currency__c'].value
                };
        console.log('Onload: '+fields.Referral_Structure_Partners__c);
        var errorMessage = this.checkFormValid(fields);
        if(this.foundError){
            this.template.querySelector('[data-id="formerror"]').setError(errorMessage);
        }
        else{
            this.template.querySelector('[data-id="formerror"]').setError(null);
        }
    }

    handleSubmit(event){
        event.preventDefault();
        const fields = event.detail.fields;
        var errorMessage = this.checkFormValid(fields);
        console.log('Error: '+this.foundError+' Message: '+errorMessage);
        
        if(this.foundError){
            this.template.querySelector('[data-id="formerror"]').setError(errorMessage);
        }
        else{
            this.template.querySelector('[data-id="formerror"]').setError(null);
            this.template.querySelector('lightning-record-form').submit(fields);
        }
            
    }

    handleSuccess(event) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Account was updated sucessfully.',
                variant: 'success',
            })
        );
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    
    handleNavigate() {
        console.log('URL: '+this.dsUrl.replaceAll('{!Account.Id}',this.recordId).replaceAll('{!Account.Name}',this.name));
        
        const config = {
            type: 'standard__webPage',
            attributes: {
                url: this.dsUrl.replaceAll('{!Account.Id}',this.recordId).replaceAll('{!Account.Name}',this.name),
                // https://na11.springcm.com/atlas/doclauncher/eos/Referral%20Partner%20Agreement?aid=26515&eos[0].Id=001E100000FTy6t&eos[0].System=Salesforce&eos[0].Type=Account&eos[0].Name=Test+Account+for+Self+Serve+36+2024-01-31+16%3A36%3A42&eos[0].ScmPath=/Salesforce/x
                //https://uatna11.springcm.com/atlas/doclauncher/eos/Referral Partner Agreement?aid=66548&eos[0].Id={!Account.Id}&eos[0].System=Salesforce&eos[0].Type=Account&eos[0].Name={!Account.Name}&eos[0].ScmPath=/Salesforce/
            }
        };
        console.log(config);
        this[NavigationMixin.Navigate](config);
        this.closeQuickAction();
    }
    
}