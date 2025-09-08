import { LightningElement, api, wire, track } from "lwc";
import syncArticle from "@salesforce/apex/ArticleController.syncArticle";
import intercomStartSync from "@salesforce/apex/ArticleController.intercomStartSync";
import getZendeskSyncStatus from "@salesforce/apex/ArticleController.getZendeskSyncStatus";
import getIntercomSyncStatus from "@salesforce/apex/ArticleController.getIntercomSyncStatus";
import momentjs from "@salesforce/resourceUrl/momentjs";
import { loadScript } from "lightning/platformResourceLoader";
import { subscribe, unsubscribe } from "lightning/empApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { publish, MessageContext } from "lightning/messageService";
import recordUpdated from "@salesforce/messageChannel/RecordUpdatedChannel__c";

export default class SyncStatusIndicator extends LightningElement {
  @api recordId;

  @track articleError;
  @track statusError;
  @track intercomStatusError;
  @track intercom = {
    loading: false,
    title: "Intercom Publication Status"
  };
  @track zendesk = {
    loading: false,
    title: "Zendesk Publication Status"
  };

  finishChannelName = "/event/SyncFinishedEvent__e";
  startChannelName = "/event/SyncStartedEvent__e";
  topicAssignedChannelName = "/event/TopicAssigned__e";
  finishSubscription = {};
  startSubscription = {};
  topicAssignedSubscription = {};
  articleId;
  status;
  lastSync;
  formattedDate;
  statusMessage;
  syncDataId;
  isSyncedVersion;
  syncedVersion;
  articleVersion;
  loading = false;
  show = true;
  mainUpdating;
  articleUpdating;
  topicsUpdating;
  attachmentsUpdating;
  abort = false;
  categoryCount = 0;
  intercomMainUpdating;
  // intercomArticleUpdating;
  intercomAbort = false;
  intercomCategoryCount = 0;

  connectedCallback() {
    // console.log("Sync status LWC loaded");

    this.resetFinishEventCount();
    this.resetIntercomFinishEventCount();

    this.getZendeskSyncStatus();

    this.getIntercomArticleSyncStatus();

    const startMessageCallback = (response) => {
      console.log("startMessageCallback.New message received: ", JSON.stringify(response));
      const messageSource = response.data.payload.Source__c;
      if(messageSource === 'INTERCOM'){
        this.intercomCategoryCount = response.data.payload.categoryCount__c;
      }else{
        this.categoryCount = response.data.payload.categoryCount__c;
      }
    };

    subscribe(this.startChannelName, -1, startMessageCallback).then(
      (response) => {
        // console.log(
        //   "Subscription request sent to: ",
        //   JSON.stringify(response.channel)
        // );
        this.startSubscription = response;
      }
    );

    const finishMessageCallback = (response) => {
      const messageSource = response.data.payload.Source__c;
      //console.log("New message received: ", JSON.stringify(response));
      if(messageSource === 'INTERCOM'){
        this.onIntercomFinsishMessageCallback(response);
      }else{
        this.onZendeskFinsishMessageCallback(response)
      }
    };

    subscribe(this.finishChannelName, -1, finishMessageCallback).then(
      (response) => {
        // console.log(
        //   "Subscription request sent to: ",
        //   JSON.stringify(response.channel)
        // );
        this.finishSubscription = response;
      }
    );

    const topicAssignedCallback = (response) => {
      console.log("topicAssignedCallback. New message received: ", JSON.stringify(response));
      this.getZendeskSyncStatus();
      this.getIntercomArticleSyncStatus();
    };

    subscribe(this.topicAssignedChannelName, -1, topicAssignedCallback).then(
      (response) => {
        // console.log(
        //   "Subscription request sent to: ",
        //   JSON.stringify(response.channel)
        // );
        this.topicAssignedSubscription = response;
      }
    );
  }

  disconnectedCallback() {
    unsubscribe(this.finishSubscription, (response) => {
      // console.log("unsubscribe() response: ", JSON.stringify(response));
    });
    unsubscribe(this.startSubscription, (response) => {
      // console.log("unsubscribe() response: ", JSON.stringify(response));
    });
    unsubscribe(this.topicAssignedSubscription, (response) => {
      // console.log("unsubscribe() response: ", JSON.stringify(response));
    });
  }

  @wire(MessageContext)
  messageContext;

  finishedAllUpdates() {
    return (
      (this.mainUpdating === 1 &&
        this.articleUpdating === this.categoryCount &&
        this.topicsUpdating === this.categoryCount &&
        this.attachmentsUpdating === this.categoryCount) ||
      this.abort
    );
  }

  finishedAllIntercomUpdates() {
    console.log('finishedAllIntercomUpdates. this.intercomMainUpdating: ',this.intercomMainUpdating, ' this.intercomCategoryCount: ',this.intercomCategoryCount, ' this.intercomAbort: ',this.intercomAbort);
    return (this.intercomMainUpdating === 1 || this.intercomAbort);
    // return (
    //   (this.intercomMainUpdating === 1 &&
    //     this.intercomArticleUpdating === this.intercomCategoryCount ) ||
    //   this.intercomAbort
    // );
  }

  resetFinishEventCount() {
    this.mainUpdating = 0;
    this.articleUpdating = 0;
    this.topicsUpdating = 0;
    this.attachmentsUpdating = 0;
  }

  resetIntercomFinishEventCount() {
    this.intercomMainUpdating = 0;
    // this.intercomArticleUpdating = 0;
  }

  onZendeskFinsishMessageCallback(response){
    console.log("onZendeskFinsishMessageCallback. New message received: ", JSON.stringify(response));
      //console.log("New message received: ", JSON.stringify(response));

      let articleVersionId = response.data.payload.ArticleVersionId__c;
      let type = response.data.payload.type__c;

      if (articleVersionId === this.recordId) {
        switch (type) {
          case "MAIN":
            this.mainUpdating++;
            break;
          case "ARTICLE":
            this.articleUpdating++;
            break;
          case "TOPICS":
            this.topicsUpdating++;
            break;
          case "ATTACHMENTS":
            this.attachmentsUpdating++;
            break;
          case "ABORT":
            this.abort = true;
            break;
          default:
            break;
        }
      }

      if (this.finishedAllUpdates()) {
        const payload = { recordId: this.recordId };
        publish(this.messageContext, recordUpdated, payload);

        this.resetFinishEventCount();
        this.getZendeskSyncStatus();
      }

      if (response.data.payload.Message__c) {
        const evt = new ShowToastEvent({
          title: "Failed to sync to Zendesk",
          message: response.data.payload.Message__c,
          variant: "error"
        });
        this.dispatchEvent(evt);
      }
  }

  onIntercomFinsishMessageCallback(response){
    console.log("onIntercomFinsishMessageCallback. New message received: ", JSON.stringify(response));
      //console.log("New message received: ", JSON.stringify(response));

      let articleVersionId = response.data.payload.ArticleVersionId__c;
      let type = response.data.payload.type__c;

      if (articleVersionId === this.recordId) {
        switch (type) {
          case "MAIN":
            this.intercomMainUpdating++;
            break;
          // case "ARTICLE":
          //   this.intercomArticleUpdating++;
          //   break;
          case "ABORT":
            this.intercomAbort = true;
            break;
          default:
            break;
        }
      }

      if (this.finishedAllIntercomUpdates()) {
        console.log('Intercom finishedAllIntercomUpdates *******');
        const payload = { recordId: this.recordId };
        publish(this.messageContext, recordUpdated, payload);

        this.resetIntercomFinishEventCount();
        console.log('Intercom invoke  getIntercomArticleSyncStatus*******');
        this.getIntercomArticleSyncStatus();
      }

      if (response.data.payload.Message__c) {
        const evt = new ShowToastEvent({
          title: "Failed to sync to Intercom",
          message: response.data.payload.Message__c,
          variant: "error"
        });
        this.dispatchEvent(evt);
      }
  }

  async getZendeskSyncStatus() {
    this.zendesk.loading = true;
    await getZendeskSyncStatus({ articleVersionId: this.recordId })
      .then((response) => {
        if (response.ok) {
          let data = response.successObject;
          this.zendesk.lastSync = data.lastSync;
          this.zendesk.statusMessage = data.statusMessage;
          this.zendesk.syncDataId = data.syncDataId;
          this.zendesk.isSyncedVersion = data.isSyncedVersion;
          this.zendesk.status = data.status;
          this.zendesk.syncedVersion = data.syncedVersion;
        } else {
          this.zendesk.statusError = response.errorMsg;
        }
      })
      .catch((error) => {
        this.zendesk.statusError = "Unknown error";
        if (Array.isArray(error.body)) {
          this.zendesk.statusError = error.body
            .map((e) => e.message)
            .join(", ");
        } else if (typeof error.body.message === "string") {
          this.zendesk.statusError = error.body.message;
        }
      });

    if (!this.dataUpdating) {
      this.zendesk.loading = false;
    }
  }

  async getIntercomArticleSyncStatus() {
    this.intercom.loading = true;
    console.log('getIntercomArticleSyncStatus to invoke  getIntercomSyncStatus*******');
    try {
      const intercomResponse = await getIntercomSyncStatus({
        articleVersionId: this.recordId
      });
      console.log('getIntercomArticleSyncStatus.intercomResponse : ',intercomResponse);
      if (intercomResponse.ok) {
        const responseData = intercomResponse.successObject;

        this.intercom.lastSync = responseData.lastSync;
        this.intercom.statusMessage = responseData.statusMessage;
        this.intercom.syncDataId = responseData.syncDataId;
        this.intercom.isSyncedVersion = responseData.isSyncedVersion;
        this.intercom.status = responseData.status;
        this.intercom.syncedVersion = responseData.syncedVersion;
      } else {
        this.intercom.statusError = intercomResponse.errorMsg;
      }
    } catch (err) {
      this.intercom.statusError = "Unknown error";
      if (Array.isArray(err.body)) {
        this.intercom.statusError = err.body.map((e) => e.message).join(", ");
      } else if (typeof err.body.message === "string") {
        this.intercom.statusError = err.body.message;
      }
    }
    this.intercom.loading = false;
  }

  renderedCallback() {
    const dateFormat = "YYYY-MM-DD HH:mm:ss";
    loadScript(this, momentjs)
      .then(() => {
        var dateUtc = moment.utc(this.zendesk.lastSync, dateFormat);
        var localDate = moment(dateUtc).local();
        this.zendesk.formattedDate = localDate.fromNow();
        const intercomSyncDateUtc = moment.utc(
          this.intercom.lastSync,
          dateFormat
        );
        const intercomSyncLocalDate = moment(intercomSyncDateUtc).local();
        this.intercom.formattedDate = intercomSyncLocalDate.fromNow();
      })
      .catch((error) => {
        // console.log("Load momentjs error", error);
      });
  }

  async syncToIntercom() {
    this.intercom.loading = true;
    try {
      const responseData = await intercomStartSync({
        articleVersionId: this.recordId
      });
      if (!responseData.ok) {
        // if response not ok
        let message = responseData.errorMsg;
        const evt = new ShowToastEvent({
          title: "Failed to sync to Intercom",
          message: message,
          variant: "error"
        });
        this.dispatchEvent(evt);
        this.intercom.loading = false;
      }
    } catch (err) {
      let errorMessage = err.body.message;
      let heapMessage = "Apex heap size too large";
      const message = errorMessage.includes(heapMessage)
        ? "File attachment limit exceeded. Please remove some attached files and try again."
        : "Something went wrong. Please try again later.";
      const evt = new ShowToastEvent({
        title: "Failed to sync to Intercom",
        message: message,
        variant: "error"
      });
      this.dispatchEvent(evt);
      this.intercom.loading = false;
    }
    //TODO: remove this.getIntercomArticleSyncStatus() call when we start supporting events with intercom sync article
    //and set intercom loader to false on completion of the intercomStartSync call
    // this.getIntercomArticleSyncStatus();
    // this.intercom.loading = false;
  }

  handleSyncClick() {
    this.syncToIntercom();
    this.zendesk.loading = true;
    syncArticle({ articleVersionId: this.recordId })
      .then((response) => {
        if (!response.ok) {
          // if response not ok
          let message = response.errorMsg;
          const evt = new ShowToastEvent({
            title: "Failed to sync to Zendesk",
            message: message,
            variant: "error"
          });
          this.dispatchEvent(evt);
          this.zendesk.loading = false;
        }
      })
      .catch((error) => {
        let message = error.body.message;
        let heapMessage = "Apex heap size too large";
        const evt = new ShowToastEvent({
          title: "Failed to sync to Zendesk",
          message: message.includes(heapMessage)
            ? "File attachment limit exceeded. Please remove some attached files and try again."
            : "Something went wrong. Please try again later.",
          variant: "error"
        });
        this.dispatchEvent(evt);
        this.zendesk.loading = false;
      });
  }

  get showZendeskSyncStatus() {
    return this.zendesk.status != null && !this.zendesk.hasErrors;
  }

  get showIntercomSyncStatus() {
    return this.intercom.status !== null && !this.intercom.hasErrors;
  }

  get showZendeskLastSync() {
    return (
      this.zendesk.lastSync !== undefined &&
      this.zendesk.isSyncedVersion &&
      this.zendesk.status !== 3 &&
      this.zendesk.status !== 4
    );
  }

  get showIntercomLastSync() {
    return (
      this.intercom.lastSync !== undefined &&
      this.intercom.isSyncedVersion &&
      this.intercom.status !== 3 &&
      this.intercom.status !== 4
    );
  }

  getStatusColorClass(status) {
    switch (status) {
      case null:
      case 0:
        return "status_default";
      case 1:
        return "status_success";
      case 2:
        return "status_failed";
      case 3:
        return "status_warning";
      case 4:
        return "status_default";
      default:
        return "";
    }
  }

  getStatusTitle(status) {
    switch (status) {
      case null:
      case 0:
        return "NOT PUBLISHED";
      case 1:
        return "PUBLISHED";
      case 2:
        return "FAILED";
      case 3:
        return "OUTDATED";
      case 4:
        return "ARCHIVED";
      default:
        return "";
    }
  }

  getStatusIcon(status) {
    switch (status) {
      case null:
      case 0:
        return "utility:ban";
      case 1:
        return "utility:success";
      case 2:
        return "utility:warning";
      case 3:
        return "utility:warning";
      case 4:
        return "utility:archive";
      default:
        return "";
    }
  }

  get zendeskComponentProps() {
    return {
      ...this.zendesk,
      articleId: this.articleId,
      articleError: this.articleError,
      hasErrors: this.articleError || this.zendesk.statusError,
      showLastSync: this.showZendeskLastSync,
      showStatus: this.showZendeskSyncStatus,
      showStatusMessage:
        this.showZendeskSyncStatus &&
        (this.zendesk.status === 2 || this.zendesk.status === 3),
      showSyncedVersion:
        this.zendesk.isSyncedVersion === false &&
        this.zendesk.syncedVersion !== undefined,
      statusColorClass: this.getStatusColorClass(this.zendesk.status),
      statusIcon: this.getStatusIcon(this.zendesk.status),
      statusTitle: this.getStatusTitle(this.zendesk.status)
    };
  }

  get intercomComponentProps() {
    return {
      ...this.intercom,
      articleId: this.articleId,
      articleError: this.articleError,
      hasErrors: this.articleError || this.intercom.statusError,
      showLastSync: this.showIntercomLastSync,
      showStatus: this.showIntercomSyncStatus,
      showStatusMessage:
        this.showIntercomSyncStatus &&
        (this.intercom.status === 2 || this.intercom.status === 3),
      showSyncedVersion:
        this.intercom.isSyncedVersion === false &&
        this.intercom.syncedVersion !== undefined,
      statusColorClass: this.getStatusColorClass(this.intercom.status),
      statusIcon: this.getStatusIcon(this.intercom.status),
      statusTitle: this.getStatusTitle(this.intercom.status)
    };
  }
}