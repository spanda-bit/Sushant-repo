import { LightningElement, api, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import getArticleProperties from "@salesforce/apex/CategoryController.getArticleProperties";
import updateArticleProperties from "@salesforce/apex/CategoryController.updateArticleProperties";
import getZendeskSyncStatus from "@salesforce/apex/ArticleController.getZendeskSyncStatus";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { refreshApex } from "@salesforce/apex";
import { publish, subscribe, MessageContext } from "lightning/messageService";
import recordUpdated from "@salesforce/messageChannel/RecordUpdatedChannel__c";

export default class ArticleProperties extends LightningElement {
  @api recordId;

  finishChannelName = "/event/SyncFinishedEvent__e";
  hasExternal;
  loadedArticleProperties;
  originalValues;
  values;
  changesDetected;
  wiredArticlePropertiesData;
  syncStatus;
  loading = false;
  subscription = null;

  get show() {
    return (
      this.hasExternal &&
      this.loadedArticleProperties &&
      typeof this.record.data !== 'undefined' &&
      this.record.data.fields.PublishStatus.value === "Online" &&
      this.syncStatus === 1
    );
  }

  @wire(MessageContext)
  messageContext;

  @wire(getRecord, {
    recordId: "$recordId",
    fields: ["Knowledge__kav.PublishStatus"]
  })
  record;

  @wire(getArticleProperties, { articleVersionId: "$recordId" })
  wiredArticleProperties(result) {
    this.wiredArticlePropertiesData = result;
    if (result.data) {
      let response = result.data;
      if (response.ok) {
        let data = JSON.parse(response.successObject);
        let articlePropertiesByCategoryData = data.articlePropertiesByCategory;
        let newData = [];
        Object.keys(articlePropertiesByCategoryData).forEach(function (key) {
          newData.push({
            propsList: articlePropertiesByCategoryData[key],
            categoryLabel: key
          });
        });
        this.articlePropertiesByCategory = newData;
        this.hasExternal = data.show;

        for (var category of this.articlePropertiesByCategory) {
          var propsList = category.propsList;
          for (var props of propsList) {
            props.promotedId = props.sectionId + "-promoted";
            props.commentsId = props.sectionId + "-comments";
          }
        }

        this.newArticlePropertiesByCategory = JSON.parse(
          JSON.stringify(this.articlePropertiesByCategory)
        );

        this.setCheckboxes();

        this.loadedArticleProperties = newData.length > 0;
        this.error = undefined;
      } else {
        // if response not ok
        this.error = response.errorMsg;
        this.categories = [];
      }
    } else if (result.error) {
      this.error = result.error;
      this.categories = [];
    }
  }

  connectedCallback() {
    this.getZendeskSyncStatus();

    this.loadedArticleProperties = false;
    this.changesDetected = false;

    this.subscription = subscribe(this.messageContext, recordUpdated, () => {
      this.getZendeskSyncStatus();
      refreshApex(this.wiredArticlePropertiesData);
    });
  }

  disconnectedCallback() {}

  handleCheckboxClick(event) {
    this.updateValues(event);
    this.setCheckboxes();
    this.checkForChanges();
  }

  updateValues(event) {
    var checked = event.target.checked;
    var property = event.target.dataset.property;
    var categoryLabel = event.target.dataset.categorylabel;
    var sectionId = event.target.dataset.sectionid;

    var category = this.newArticlePropertiesByCategory.find(
      (category) => category.categoryLabel == categoryLabel
    );
    var propsList = category.propsList;

    // if checking a promoted checkbox, uncheck the one that's already checked for that category
    if (property == "promoted" && checked) {
      var propsToDisable = propsList.find((props) => props.promoted);
      if (propsToDisable) {
        propsToDisable.promoted = false;
      }
    }

    var props = propsList.find(
      (props) => props.sectionId.toString() == sectionId
    );
    props[property] = checked;
  }

  setCheckboxes() {
    let checkboxes = this.template.querySelectorAll('[data-id="checkbox"]');
    checkboxes.forEach((checkbox) => {
      var categoryLabel = checkbox.dataset.categorylabel;
      var sectionId = checkbox.dataset.sectionid;
      var property = checkbox.dataset.property;

      var category = this.newArticlePropertiesByCategory.find(
        (category) => category.categoryLabel == categoryLabel
      );
      var propsList = category.propsList;
      var props = propsList.find(
        (props) => props.sectionId.toString() == sectionId
      );
      checkbox.checked = props ? props[property] : false;
    });
  }

  checkForChanges() {
    this.changesDetected = !this.deepEqual(
      this.articlePropertiesByCategory,
      this.newArticlePropertiesByCategory
    );
  }

  renderedCallback() {
    this.setCheckboxes();
  }

  handleSaveClick() {
    this.loading = true;
    var articlePropertiesList = [];
    for (var category of this.articlePropertiesByCategory) {
      articlePropertiesList = articlePropertiesList.concat(category.propsList);
    }
    var newArticlePropertiesList = [];
    for (var category of this.newArticlePropertiesByCategory) {
      newArticlePropertiesList = newArticlePropertiesList.concat(
        category.propsList
      );
    }
    updateArticleProperties({
      articleVersionId: this.recordId,
      articlePropertiesList: articlePropertiesList,
      newArticlePropertiesList: newArticlePropertiesList
    })
      .then((response) => {
        if (response.ok) {
          const evt = new ShowToastEvent({
            title: "Zendesk Article Properties Updated",
            message:
              "The article properties have been successfully saved to Zendesk",
            variant: "success"
          });
          this.articlePropertiesByCategory = JSON.parse(
            JSON.stringify(this.newArticlePropertiesByCategory)
          );
          this.dispatchEvent(evt);

          const payload = { recordId: this.recordId };
          publish(this.messageContext, recordUpdated, payload);
        } else {
          // if response not ok
          const evt = new ShowToastEvent({
            title: "Zendesk Article Properties Update Failed",
            message: response.errorMsg,
            variant: "success"
          });
          this.dispatchEvent(evt);
        }
      })
      .catch((error) => {
        // console.log("Update positions error", error);
        const evt = new ShowToastEvent({
          title: "Zendesk Article Properties Update Failed",
          message: error,
          variant: "success"
        });
        this.dispatchEvent(evt);
      })
      .finally(() => {
        this.changesDetected = false;
        this.loading = false;
      });
  }

  handleCancelClick() {
    this.newArticlePropertiesByCategory = JSON.parse(
      JSON.stringify(this.articlePropertiesByCategory)
    );
    this.setCheckboxes();
    this.checkForChanges();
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
        // console.log("error sync data", error);
        this.syncStatus = 0;
      });
  }

  // aux functions

  deepEqual(object1, object2) {
    const keys1 = Object.keys(object1);
    const keys2 = Object.keys(object2);

    if (keys1.length !== keys2.length) {
      return false;
    }

    for (const key of keys1) {
      const val1 = object1[key];
      const val2 = object2[key];
      const areObjects = this.isObject(val1) && this.isObject(val2);
      if (
        (areObjects && !this.deepEqual(val1, val2)) ||
        (!areObjects && val1 !== val2)
      ) {
        return false;
      }
    }

    return true;
  }

  isObject(object) {
    return object != null && typeof object === "object";
  }
}