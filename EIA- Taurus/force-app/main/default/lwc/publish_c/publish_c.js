import { LightningElement, api, wire } from "lwc";
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import syncArticle from "@salesforce/apex/ArticleController.syncArticle";
import { publish, MessageContext } from "lightning/messageService";
import recordUpdated from "@salesforce/messageChannel/RecordUpdatedChannel__c";

export default class Publish_c extends LightningElement {
  data;
  error;
  @api recordId;

  @wire(MessageContext)
  messageContext;

  connectedCallback() {
    console.log("LWC loaded, id: " + this.recordId);

    syncArticle({ articleVersionId: this.recordId })
      .then((result) => {
        console.log("Sync set");
        this.contacts = result;

        getRecordNotifyChange([{ recordId: this.recordId }]);

        const payload = { recordId: this.recordId };
        publish(this.messageContext, recordUpdated, payload);

        const closeQA = new CustomEvent("close");
        this.dispatchEvent(closeQA);
      })
      .catch((error) => {
        console.log("Sync failed: " + JSON.stringify(error));
        this.error = error;
      });
  }
}