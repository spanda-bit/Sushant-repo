import { LightningElement, api, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import canArchiveOnSalesforce from "@salesforce/apex/ArticleController.canArchiveOnSalesforce";
import archiveOnSalesforce from "@salesforce/apex/ArticleController.archiveOnSalesforce";

const ARTICLE_FIELDS = [
  "Knowledge__kav.Title",
  "Knowledge__kav.KnowledgeArticleId"
];

export default class Archive_c extends LightningElement {
  title;
  error;
  showError;
  canArchive;
  loading;
  @api recordId;

  @wire(getRecord, { recordId: "$recordId", fields: ARTICLE_FIELDS })
  article({ error, data }) {
    if (error) {
      // console.log("error article", error);
      this.error = "Unknown error";
      if (Array.isArray(error.body)) {
        this.error = error.body.map((e) => e.message).join(", ");
      } else if (typeof error.body.message === "string") {
        this.error = error.body.message;
      }
    } else if (data) {
      // console.log("success article", data);
      this.title = data.fields.Title.value;
      this.knowledgeArticleId = data.fields.KnowledgeArticleId.value;
      this.canBeArchived();
    }
  }

  connectedCallback() {
    this.loading = true;
    // console.log("LWC loaded, id: " + this.recordId);
  }

  canBeArchived() {
    canArchiveOnSalesforce({ knowledgeArticleId: this.knowledgeArticleId })
      .then((response) => {
        if (response.ok) {
          let canArchive = response.successObject;
          this.canArchive = canArchive;
        } else {
          // if response not ok
          this.showError = true;
          this.error = response.errorMsg;
        }
      })
      .catch((error) => {
        // console.log("Sync failed: " + JSON.stringify(error));
        // console.log("Sync failed2: " + error);
        this.showError = true;
        this.error = error.body.message;
      })
      .finally(() => {
        this.loading = false;
      });
  }

  cancel() {
    const closeQA = new CustomEvent("close");
    this.dispatchEvent(closeQA);
  }

  archive() {
    this.loading = true;
    archiveOnSalesforce({ articleVersionId: this.recordId })
      .then((response) => {
        if (response.ok) {
          getRecordNotifyChange([{ recordId: this.recordId }]);

          const closeQA = new CustomEvent("close");
          this.dispatchEvent(closeQA);
        } else {
          // if response not ok
          this.showError = true;
          this.error = response.errorMsg;
          this.loading = false;
        }
      })
      .catch((error) => {
        // console.log("Sync failed: " + JSON.stringify(error));
        // console.log("Sync failed2: " + error);
        this.showError = true;
        this.error = error.body.message;
        this.loading = false;
      });
  }
}