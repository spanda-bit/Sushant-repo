import { LightningElement } from 'lwc';
import getKBQuickLinks from '@salesforce/apex/KnowledgeCommunityHelper.getCustomSettings';

export default class knowledgeCommunityReports extends LightningElement {
    isShowTable = false;
    columnsRec = [];
    dataRec = [];
    connectedCallback() {
        getKBQuickLinks().then(response => {
            if (response) {
                this.isShowTable = true;
                response.forEach(currentItem => {
                    this.dataRec.push({ "Title": currentItem.Title__c, "accountIdForURL": currentItem.Account_Id_For_URL__c });
                });
                this.columnsRec = [
                    { label: 'Title', fieldName: 'accountIdForURL', type: 'url', typeAttributes: { label: { fieldName: 'Title' }, target: '_blank' } }
                ];
            } else {
                this.isShowTable = false;
            }
        });
    };
}