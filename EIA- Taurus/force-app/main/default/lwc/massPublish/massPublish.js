import { LightningElement, api, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getArticles from "@salesforce/apex/ArticleVersionDAO.getArticles";
import getSyncDataForArticleVersions from "@salesforce/apex/ArticleSyncDataDAO.getSyncDataForArticleVersions";
import getIntercomSyncDataForArticleVersions from "@salesforce/apex/IntercomArticleSyncDataDAO.getSyncDataForArticleVersions";
import syncArticle from "@salesforce/apex/ArticleController.syncArticle";
import intercomStartSync from "@salesforce/apex/ArticleController.intercomStartSync";
import { subscribe, unsubscribe } from "lightning/empApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class MassPublish extends NavigationMixin(LightningElement) {
  @api articleIds;

  @track articles;
  articlesToSync = [];
  articlesLoaded;
  articlesToSkip = [];
  finishChannelName = "/event/SyncFinishedEvent__e";
  startChannelName = "/event/SyncStartedEvent__e";
  loading = false;
  intercomLoading = false;
  loadingData;
  showFinish = false;
  showIntercomFinish = false;
  articleSyncData = [];
  intercomArticleSyncData = [];
  archiveMessages = new Map();
  intercomArchiveMessages = new Map();
  articleCount;
  counters;
  finishedSyncs;
  intercomFinishedSyncs;

  connectedCallback() {
    let ids = this.articleIds[0];
    this.articles = ids.split(",");
    this.articlesLoaded = false;
    this.articleCount = 0;
    this.finishedSyncs = 0;
    this.intercomFinishedSyncs = 0;
    this.counters = {};
    this.intercomCounters = {};
    this.loadingData = [];

    this.articles.forEach((articleVersionId) => {
      this.counters[articleVersionId] = {};
      this.counters[articleVersionId].categoryCount = 0;
      this.counters[articleVersionId].mainCounter = 0;
      this.counters[articleVersionId].topicsCounter = 0;
      this.counters[articleVersionId].attachmentsCounter = 0;
      this.counters[articleVersionId].articleCounter = 0;
      this.counters[articleVersionId].abort = false;

      this.intercomCounters[articleVersionId] = {};
      this.intercomCounters[articleVersionId].categoryCount = 0;
      this.intercomCounters[articleVersionId].mainCounter = 0;
      // this.intercomCounters[articleVersionId].articleCounter = 0;
      this.intercomCounters[articleVersionId].abort = false;
    });

    getArticles({ articleVersionIds: this.articles })
      .then((response) => {
        // console.log("Articles obtained", response);

        this.articlesToSync = response.filter((article) => {
          return (
            article.PublishStatus === "Online" ||
            article.PublishStatus === "Archived"
          );
        });

        this.articlesToSync.forEach((article) => {
          this.loadingData.push({
            articleId: article.Id,
            title: article.Title,
            finished: false,
            isIntercomSyncFinsihed: false,
          });
        });

        this.articlesToSkip = response.filter((article) => {
          return article.PublishStatus === "Draft";
        });

        this.articles = this.articlesToSync.map((article) => {
          return article.Id;
        });

        this.articleCount = this.articles.length;
        this.articlesLoaded = true;

        // console.log("Articles to Sync", this.articlesToSync);
        // console.log("Articles to Skip", this.articlesToSkip);
      })
      .catch((error) => {
        // console.log("Titles not obtained: " + JSON.stringify(error));
      });

    const finishMessageCallback = (response) => {
      // console.log("New message received (Finish): ", JSON.stringify(response));

      const responseObj = JSON.parse(JSON.stringify(response)); // workaround to not getting a proxy object

      const articleVersionId = responseObj.data.payload.ArticleVersionId__c;
      const messageSource = responseObj.data.payload.Source__c;
      // const archiveMessage = responseObj.data.payload.Message__c;
      console.log('finishMessageCallback ******* messageSource:',messageSource,' response: ',responseObj);

      if (this.articles.includes(articleVersionId)) {
        if(messageSource === "INTERCOM"){
          this.onIntercomFinsishMessageCallback(response);
        }else{
          this.onZendeskFinsishMessageCallback(response);
        }
      }
    };

    const startMessageCallback = (response) => {
      // console.log("New message received: (start)", JSON.stringify(response));
      const messageSource = response.data.payload.Source__c;
      console.log('startMessageCallback ******* messageSource:',messageSource,' response: ',JSON.parse(JSON.stringify(response)));
      if(messageSource === "INTERCOM" && this.intercomCounters[response.data.payload.articleVersionId__c]){
        this.intercomCounters[response.data.payload.articleVersionId__c].categoryCount =
        response.data.payload.categoryCount__c;
        
      }else if(this.counters[response.data.payload.articleVersionId__c]){
        this.counters[response.data.payload.articleVersionId__c].categoryCount =
        response.data.payload.categoryCount__c;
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

    subscribe(this.finishChannelName, -1, finishMessageCallback).then(
      (response) => {
        // console.log(
        //   "Subscription request sent to: ",
        //   JSON.stringify(response.channel)
        // );
        this.finishSubscription = response;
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
  }

  onZendeskFinsishMessageCallback(response){
    const responseObj = JSON.parse(JSON.stringify(response)); // workaround to not getting a proxy object
    const articleVersionId = responseObj.data.payload.ArticleVersionId__c;
    const archiveMessage = responseObj.data.payload.Message__c;
    if (articleVersionId && archiveMessage) {
      this.archiveMessages.set(articleVersionId, archiveMessage);
    }

    let type = response.data.payload.type__c;

    switch (type) {
      case "MAIN":
        this.counters[articleVersionId].mainCounter++;
        break;
      case "TOPICS":
        this.counters[articleVersionId].topicsCounter++;
        break;
      case "ATTACHMENTS":
        this.counters[articleVersionId].attachmentsCounter++;
        break;
      case "ARTICLE":
        this.counters[articleVersionId].articleCounter++;
        break;
      case "ABORT":
        this.counters[articleVersionId].abort = true;
        break;
      default:
        break;
    }

    if (this.finishedSync(articleVersionId)) {
      // console.log("Finished Sync", articleVersionId);
      this.loadingData = this.loadingData.map((el) =>
        el.articleId === articleVersionId ? { ...el, finished: true } : el
      );
      this.finishedSyncs++;
      syncArticle({ articleVersionId: this.articles[this.finishedSyncs] });
    }

    if (this.finishedSyncs >= this.articleCount) {
      this.finishedSyncs = 0;
      getSyncDataForArticleVersions({ articleVersionIds: this.articles })
        .then((result) => {
          // console.log("Articles statuses", result);

          this.articleSyncData = result;

          for (
            let index = 0;
            index < this.articleSyncData.length;
            index++
          ) {
            const item = this.articleSyncData[index];
            item.title = this.articlesToSync[index].Title;
            item.success = item.Zendesk_Sync_Status__c === 1;
            item.failure =
              item.Zendesk_Sync_Status__c === 2 ||
              item.Zendesk_Sync_Status__c === 0;

            const archiveMessageAux = this.archiveMessages.get(
              item.ArticleVersionId__c
            );
            if (archiveMessageAux) {
              item.hasArchiveMessage = true;
              item.archiveMessage = archiveMessageAux;
            }
          }
        })
        .catch((error) => {
          // console.log(
          //   "Articles statuses not obtained: " + JSON.stringify(error)
          // );
        })
        .finally(() => {
          this.loading = false;
          this.showFinish = true;
        });
    }
  }

  onIntercomFinsishMessageCallback(response){
    const articleVersionId = response.data.payload.ArticleVersionId__c;
    const archiveMessage = response.data.payload.Message__c;
    let type = response.data.payload.type__c;

    if (articleVersionId && archiveMessage) {
      this.intercomArchiveMessages.set(articleVersionId, archiveMessage);
    }

    switch (type) {
      case "MAIN":
        this.intercomCounters[articleVersionId].mainCounter++;
        break;
      // case "ARTICLE":
      //   this.intercomCounters[articleVersionId].articleCounter++;
      //   break;
      case "ABORT":
        this.intercomCounters[articleVersionId].abort = true;
        break;
      default:
        break;
    }

    if (this.isFinishedIntercomSync(articleVersionId)) {
      // console.log("Finished Sync", articleVersionId);
      this.loadingData = this.loadingData.map((el) =>
        el.articleId === articleVersionId ? { ...el, isIntercomSyncFinsihed: true } : el
      );
      this.intercomFinishedSyncs++;
      intercomStartSync({ articleVersionId: this.articles[this.intercomFinishedSyncs] });
    }

    if (this.intercomFinishedSyncs >= this.articleCount) {
      this.intercomFinishedSyncs = 0;
      getIntercomSyncDataForArticleVersions({ articleVersionIds: this.articles })
        .then((result) => {
          console.log("getIntercomSyncDataForArticleVersions JSON PARSED statuses", JSON.parse(JSON.stringify(result)));

          this.intercomArticleSyncData = result;

          for (
            let index = 0;
            index < this.intercomArticleSyncData.length;
            index++
          ) {
            const item = this.intercomArticleSyncData[index];
            item.title = this.articlesToSync[index].Title;
            item.success = item.IntercomSyncStatus__c === 1;
            item.failure =
              item.IntercomSyncStatus__c === 2 ||
              item.IntercomSyncStatus__c === 0;

            const archiveMessageAux = this.intercomArchiveMessages.get(
              item.ArticleVersionId__c
            );
            if (archiveMessageAux) {
              item.hasArchiveMessage = true;
              item.archiveMessage = archiveMessageAux;
            }
          }
        })
        .catch((err) => {
          console.error('Err. getIntercomSyncDataForArticleVersions: ',err);
        })
        .finally(() => {
          this.intercomLoading = false;
          this.showIntercomFinish = true;
        });
    }
  }

  finishedSync(articleVersionId) {
    let categoryCount = this.counters[articleVersionId].categoryCount;
    return (
      (this.counters[articleVersionId].mainCounter === 1 &&
        this.counters[articleVersionId].topicsCounter === categoryCount &&
        this.counters[articleVersionId].attachmentsCounter === categoryCount &&
        this.counters[articleVersionId].articleCounter === categoryCount) ||
      this.counters[articleVersionId].abort
    );
  }

  isFinishedIntercomSync(articleVersionId){
    console.log('isFinishedIntercomSync:::::: ',this.intercomCounters);
    // let categoryCount = this.intercomCounters[articleVersionId].categoryCount;
    return (this.intercomCounters[articleVersionId].mainCounter === 1 || this.intercomCounters[articleVersionId].abort)
    // return (
    //   (this.intercomCounters[articleVersionId].mainCounter === 1 &&
    //     this.intercomCounters[articleVersionId].articleCounter === categoryCount) ||
    //   this.intercomCounters[articleVersionId].abort
    // );
  }

  async invokeSyncToZendesk(articleVersionId){
    try{
      await syncArticle({ articleVersionId: articleVersionId });
    }catch(err){
      console.error('Err. massPublish.invokeSyncToZendesk: ',err);
      const toastEvent = new ShowToastEvent({
        title: "Failed to sync to Zendesk",
        message: "Something went wrong. Please try again later.",
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
    }
  }

  async invokeSyncToIntercom(articleVersionId){
    try{
      await intercomStartSync({ articleVersionId: articleVersionId });
    }catch(err){
      console.error('Err. massPublish.invokeSyncToIntercom: ',err);
      const toastEvent = new ShowToastEvent({
        title: "Failed to sync to Intercom",
        message: "Something went wrong. Please try again later.",
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
    }
  }

  async handlePublish(evt) {
      evt.preventDefault();
      evt.stopPropagation();

      this.loading = true;
      this.intercomLoading = true;
      this.invokeSyncToZendesk(this.articles[0]);
      this.invokeSyncToIntercom(this.articles[0]);
  }

  handleCancel(evt) {
    evt.preventDefault();
    evt.stopPropagation();

    this[NavigationMixin.Navigate]({
      type: "standard__objectPage",
      attributes: {
        objectApiName: "Knowledge__kav",
        actionName: "list"
      }
    });
  }

  get isSyncInProgess(){
    //TODO: Uncomment || condition and remove the current temp return statement
    return this.loading || this.intercomLoading
    // return this.intercomLoading
  }

  get showHelpCenterFinish(){
    //TODO: Uncomment && condition and remove the current temp return statement
    return this.showFinish && this.showIntercomFinish;
    // return this.showFinish || this.showIntercomFinish;
  }

  get showToSync() {
    return this.articlesToSync.length > 0 && !this.showHelpCenterFinish;
  }

  get showToSkip() {
    return this.articlesToSkip.length > 0 && !this.showHelpCenterFinish;
  }

  get showNoArticles() {
    return this.articlesToSync.length === 0;
  }

  get showSuccessTitle() {
    return (
      this.articleSyncData.filter((data) => {
        return data.success;
      }).length > 0 && this.showFinish
    );
  }

  get showFailureTitle() {
    return (
      this.articleSyncData.filter((data) => {
        return data.failure;
      }).length > 0 && this.showFinish
    );
  }

  get showIntercomSuccessTitle() {
    return (
      this.intercomArticleSyncData.filter((data) => {
        return data.success;
      }).length > 0 && this.showIntercomFinish
    );
  }

  get showIntercomFailureTitle() {
    return (
      this.intercomArticleSyncData.filter((data) => {
        return data.failure;
      }).length > 0 && this.showIntercomFinish
    );
  }
}