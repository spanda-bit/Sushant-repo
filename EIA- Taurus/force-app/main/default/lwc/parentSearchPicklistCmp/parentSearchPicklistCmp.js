import { LightningElement } from 'lwc';

export default class ParentSearchPicklistCmp extends LightningElement {
    dataRecord={};

    objectApiName = 'Country__c';
    fields = ['Id,Name','Local_Currency__c'];
    filterCondition = 'Active__c = true';
    pickListLabel = "Country";
    displayField = 'Name';
    
    handleCountrySelected(event) {
        console.log('event detail: ' + JSON.stringify(event.detail));
        let dataRecord = event.detail.data;
        this.dataRecord = dataRecord;
    }

    handleClear(event) {
        let dataRecord = {Id: '', Name: ''}
        this.dataRecord = dataRecord
    }
}