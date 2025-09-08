import { LightningElement, api, wire} from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import getCategoryOrderedArticles from "@salesforce/apex/CategoryController.getCategoryOrderedArticles";
import updateArticlePositions from "@salesforce/apex/CategoryController.updateArticlePositions";
import getZendeskSyncStatus from "@salesforce/apex/ArticleController.getZendeskSyncStatus";
import sortablejs from "@salesforce/resourceUrl/sortablejs";
import { loadScript } from "lightning/platformResourceLoader";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
// import { subscribe, unsubscribe } from "lightning/empApi";
import { subscribe, MessageContext } from "lightning/messageService";
import recordUpdated from "@salesforce/messageChannel/RecordUpdatedChannel__c";

export default class ArticleOrder extends LightningElement {
  @api recordId;

  finishChannelName = "/event/SyncFinishedEvent__e";
  articlesByCategoryAndSection;
  loadedArticles;
  changesDetected;
  changedData;
  subscription;
  hasExternal;
  wireCategoryData;
  syncStatus;
  loading = false;
  sortableInstances;
  subscription = null;

  get show() {
    return (
      this.hasExternal &&
      this.loadedArticles &&
      typeof this.record.data !== 'undefined' &&
      this.record.data.fields.PublishStatus.value === "Online" &&
      this.syncStatus === 1
    );
  }

  @wire(getRecord, {
    recordId: "$recordId",
    fields: ["Knowledge__kav.PublishStatus"]
  })
  record;

  @wire(MessageContext)
  messageContext;

  @wire(getCategoryOrderedArticles, { articleId: "$recordId" })
  wiredArticles(result) {
    this.wireCategoryData = result;
    if (result.data) {
      let response = result.data;
      if (response.ok) {
        let data = JSON.parse(response.successObject);
        let articleData = data.articles;
        let newData = [];
        Object.keys(articleData).forEach(function (key) {
          var articlesBySection = articleData[key];
          var newData2 = [];
          Object.keys(articlesBySection).forEach(function (key2) {
            var articles = articlesBySection[key2];
            var promotedArticles = (articles != null) ? articles.filter((a) => a.promoted) : null;
            var unpromotedArticles = (articles != null) ? articles.filter((a) => !a.promoted) : null;
            newData2.push({
              existsPromoted:
                promotedArticles != null && promotedArticles.length > 0,
              existsUnpromoted:
                unpromotedArticles != null && unpromotedArticles.length > 0,
              promotedArticles: promotedArticles,
              unpromotedArticles: unpromotedArticles,
              sectionLabel: key2
            });
          });
          newData.push({ articlesBySection: newData2, categoryLabel: key });
        });
        this.articlesByCategoryAndSection = newData;
        this.loadedArticles = newData.length > 0;
        this.hasExternal = data.show;
        this.error = undefined;
      } else {
        // if response not ok
        this.error = response.errorMsg;
        this.allArticles = [];
      }
    } else if (result.error) {
      this.error = result.error;
      this.allArticles = [];
    }
    if (this.loading) {
      // if it's bringing categories after save button
      this.loading = false;
      const evt = new ShowToastEvent({
        title: "Positions Updated",
        message:
          "The article positions have been successfully saved to Zendesk",
        variant: "success"
      });
      this.dispatchEvent(evt);
    }
  }

  connectedCallback() {
    //console.log("Article order LWC loaded");

    this.getZendeskSyncStatus();

    this.allArticles = [];
    this.hasExternal = false;
    this.loadedArticles = false;
    this.changesDetected = false;
    this.changedData = {};
    this.sortableInstances = [];

    this.subscription = subscribe(this.messageContext, recordUpdated, () => {
      this.getZendeskSyncStatus();
      refreshApex(this.wireCategoryData);
    });
  }

  disconnectedCallback() {}

  renderedCallback() {
    loadScript(this, sortablejs)
      .then(() => {
        var els = this.getElementsByClassName("sortable");
        var t = this;

        [].forEach.call(t.sortableInstances, function (el) {
          el.destroy();
        });

        t.sortableInstances = [];

        [].forEach.call(els, function (el) {
          var _this = t;
          let sortableInstance = Sortable.create(el, {
            ghostClass: "ghost",
            chosenClass: "chosen",
            animation: 150,
            onEnd: function (evt) {
              _this.changesDetected = true;
              let item = evt.item;

              let parent = item.parentNode;
              let position = 1;
              for (
                let child = parent.firstChild;
                child !== null;
                child = child.nextSibling
              ) {
                let articleId = parseInt(child.dataset.articleid, 10);
                _this.changedData[articleId] = position;
                position++;
              }
            }
          });

          _this.sortableInstances.push(sortableInstance);
        });
      })
      .catch((error) => {
        // console.log("Load sortablejs error", error);
      });
  }

  handleSaveClick() {
    // console.log("Data: ", this.changedData);
    this.loading = true;
    updateArticlePositions({ articlePositions: this.changedData })
      .then((response) => {
        if (response.ok) {
          refreshApex(this.wireCategoryData);
        } else {
          // if response not ok
          this.loading = false;
          const evt = new ShowToastEvent({
            title: "Positions Update Failed",
            message: response.errorMsg,
            variant: "error"
          });
          this.dispatchEvent(evt);
        }
      })
      .catch((error) => {
        // console.log("Update positions error", error);
        this.loading = false;
        const evt = new ShowToastEvent({
          title: "Positions Update Failed",
          message: error,
          variant: "error"
        });
        this.dispatchEvent(evt);
      })
      .finally(() => {
        this.changesDetected = false;
        this.changedData = {};
      });
  }

  async getZendeskSyncStatus() {
    // console.log("GET SYNC CALLED", this.recordId);
    await getZendeskSyncStatus({ articleVersionId: this.recordId })
      .then((response) => {
        if (response.ok) {
          let data = response.successObject;
          // console.log("success sync data", data);
          this.syncStatus = data.status;
        } else {
          // if response not ok
          this.syncStatus = 0;
        }
      })
      .catch((error) => {
        //console.log("error sync data", error);
        this.syncStatus = 0;
      });
  }
}