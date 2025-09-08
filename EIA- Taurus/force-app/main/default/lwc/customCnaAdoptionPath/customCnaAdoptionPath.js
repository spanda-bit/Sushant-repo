import { LightningElement, api, wire, track } from "lwc";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { getRecord ,updateRecord} from "lightning/uiRecordApi";
import ProfileName from '@salesforce/schema/User.Profile.Name';
import NAME_FIELD from '@salesforce/schema/User.Name';
import Id from '@salesforce/user/Id';
import { refreshApex } from '@salesforce/apex';



// customLabels
import AcceptStageChange from "@salesforce/label/c.AcceptStageChange";
import CompleteStageChange from "@salesforce/label/c.CompleteStageChange";
import GPPBaseURL from "@salesforce/label/c.GPPBaseURL";
import CSMProfile from "@salesforce/label/c.CSMProfile";
import SalesProfile from "@salesforce/label/c.SalesProfile";
import MarkStageComplete from "@salesforce/label/c.MarkStageComplete";
import CSMAdoption from "@salesforce/label/c.CSMAdoption";
import SEAdoption from "@salesforce/label/c.SEAdoption";
import CSMReview from "@salesforce/label/c.CSMReview";
import Re_Assign_to_SE from "@salesforce/label/c.Re_Assign_to_SE";
import Sales_Management_New from "@salesforce/label/c.Sales_Management_New";
import CASuccessMsg from "@salesforce/label/c.CASuccessMsg";
import Re_AssignSucMsg from "@salesforce/label/c.Re_AssignSucMsg";
import CAErrorMsg from "@salesforce/label/c.CAErrorMsg";
import Onboarded from "@salesforce/label/c.Onboarded";
import CAStageChangedMsg from "@salesforce/label/c.CAStageChangedMsg";
import CAYes from "@salesforce/label/c.CAYes";
import SuccessTitle from "@salesforce/label/c.SuccessTitle";
import CADone from "@salesforce/label/c.CADone";
import CustomerlinkedwithGPP from "@salesforce/label/c.CustomerlinkedwithGPP";
import CASubmit from "@salesforce/label/c.CASubmit";
import CASave from "@salesforce/label/c.CASave";
import CACancel from "@salesforce/label/c.CACancel";
import CAEdit from "@salesforce/label/c.CAEdit";
import SECSMNotifyMsg from "@salesforce/label/c.SECSMNotifyMsg";
import successMsgSubmit from "@salesforce/label/c.successMsgSubmit";
import CSMAdoptionIssueTips from "@salesforce/label/c.successMsgSubmit";
import CSMAdoptionSucStatus from "@salesforce/label/c.CSMAdoptionSucStatus";
import ReassignmentNoteLabel from "@salesforce/label/c.ReassignmentNoteLabel";
import ReassignmentNoteSection from "@salesforce/label/c.ReassignmentNoteSection";
import MoveSeReengagement from "@salesforce/label/c.MoveSeReengagement";

import CSM_SE_Delayed_Adoption from "@salesforce/label/c.CSM_SE_Delayed_Adoption";
import SE_Re_Engagement from "@salesforce/label/c.SE_Re_Engagement";
import Re_EngageSucMsg from "@salesforce/label/c.Re_EngageSucMsg";
import reAssignmentErrorMessage from "@salesforce/label/c.reAssignmentErrorMessage";
import seReengagementerrorMessage from "@salesforce/label/c.seReengagementerrorMessage";
import SE_Re_Engagement_Details from "@salesforce/label/c.SE_Re_Engagement_Details";
import SeReEngagementNoteLabel from "@salesforce/label/c.SeReEngagementNoteLabel";
import Successful from "@salesforce/label/c.Successful";

import DelayedAdoptionerrorMessage from "@salesforce/label/c.DelayedAdoptionerrorMessage";
import CSM_Delayed_Adoption_Detail from "@salesforce/label/c.CSM_Delayed_Adoption_Detail";
import csmDelayedAdoptionNoteLabel from "@salesforce/label/c.csmDelayedAdoptionNoteLabel";
import Delayed_SucMsg from "@salesforce/label/c.Delayed_SucMsg";
import MoveToFailedStage from "@salesforce/label/c.MoveToFailedStage";

import failedtNoteSection from "@salesforce/label/c.failedtNoteSection";
import FailedErrorMessage from "@salesforce/label/c.FailedErrorMessage";
import FailedNoteLabel from "@salesforce/label/c.FailedNoteLabel";
import FailedStage from "@salesforce/label/c.FailedStage";
import Failed_StageSucMsg from "@salesforce/label/c.Failed_StageSucMsg";
import Failed_Status from "@salesforce/label/c.Failed_Status";
import SE_Adoption_under_CSM_review from "@salesforce/label/c.SE_Adoption_under_CSM_review";



//Obj fields
import CNA_STAGE from "@salesforce/schema/Customer_Adoption__c.Stage__c";
import SEReworkNeeded from "@salesforce/schema/Customer_Adoption__c.ReassignToSe__c";
import OwnerId from "@salesforce/schema/Customer_Adoption__c.OwnerId";
import SEOwner from "@salesforce/schema/Customer_Adoption__c.SE_Owner__c";
import CSMOwner from "@salesforce/schema/Customer_Adoption__c.CSM_Owner__c";
import CNAAdoption_OBJECT from "@salesforce/schema/Customer_Adoption__c";
import sendToCSMReview from "@salesforce/schema/Customer_Adoption__c.Send_To_CSM_Review__c";

import csmAdoptionNotes from "@salesforce/schema/Customer_Adoption__c.CSM_Adoption_Notes__c";
import seAdoptionNotes from "@salesforce/schema/Customer_Adoption__c.SE_Adoption_Notes__c";
import seAssignmentNotes from "@salesforce/schema/Customer_Adoption__c.Re_assignment_Note__c";

import seReengagementAttemptField from "@salesforce/schema/Customer_Adoption__c.Reengagement_Attempt__c";
import csmDelayedAttemptField from "@salesforce/schema/Customer_Adoption__c.Follow_up_Count__c";

import seReEngagementNotes from "@salesforce/schema/Customer_Adoption__c.Re_Engagement_Notes__c";
import csmDelayedAdoptionNotes from "@salesforce/schema/Customer_Adoption__c.Delayed_Adoption_Notes__c";

import seReEngagementNotesbyCSMField from "@salesforce/schema/Customer_Adoption__c.SE_Re_Engagement_Notes_by_CSM__c";
import csmDelayedAdoptionNotesbyCSMField from "@salesforce/schema/Customer_Adoption__c.Delayed_Adoption_Notes_by_CSM__c";

import isEdoptionComplete from "@salesforce/schema/Customer_Adoption__c.Is_CSM_Adoption_Complete__c";

import isSeReengagementComplete from "@salesforce/schema/Customer_Adoption__c.Is_SE_Re_Engagement_Complete__c";

import isCSMAdoptionCompleted from "@salesforce/schema/Customer_Adoption__c.Is_AP_CSM_Adoption_Required__c";



//import seAssignmentNotes from "@salesforce/schema/Customer_Adoption__c.Re_assignment_Note__c";


	

//controller changes
import getRelatedCnaRecord from '@salesforce/apex/CnaAdoptionController.getRelatedCnaRecord';
import getStageFieldsLoad from '@salesforce/apex/CnaAdoptionController.getStageFieldsLoad';
import getStageNames from '@salesforce/apex/CnaAdoptionController.getStageNames';


import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const FIELDS = [ CNA_STAGE ];

export default class customerAdoptionPath extends LightningElement {

  label ={AcceptStageChange,CompleteStageChange,
    GPPBaseURL,CSMProfile,SalesProfile,
    MarkStageComplete,CSMAdoption,CSMReview,
    SEAdoption,Re_Assign_to_SE,
    Sales_Management_New,
    CASuccessMsg,
    Re_AssignSucMsg,
    Re_EngageSucMsg,
    SE_Re_Engagement_Details,
    SeReEngagementNoteLabel,
    seReengagementerrorMessage,
    reAssignmentErrorMessage,
    Successful,
    CAErrorMsg,
    Onboarded,
    CAStageChangedMsg,CAYes,SuccessTitle,CADone,CustomerlinkedwithGPP,CASubmit,CASave,CACancel,CAEdit,
    SECSMNotifyMsg,successMsgSubmit,CSMAdoptionIssueTips,CSMAdoptionSucStatus,ReassignmentNoteLabel,ReassignmentNoteSection,
    MoveSeReengagement,SE_Re_Engagement,CSM_SE_Delayed_Adoption,
    DelayedAdoptionerrorMessage,
    CSM_Delayed_Adoption_Detail,
    csmDelayedAdoptionNoteLabel,
    Delayed_SucMsg,
    MoveToFailedStage,
    failedtNoteSection,
    FailedErrorMessage,
    FailedNoteLabel,
    FailedStage,
    Failed_StageSucMsg,
    Failed_Status,
    SE_Adoption_under_CSM_review
  };

    cnaStage =CNA_STAGE;
    @api recordId;
    @track data;
    @track cnaRecordId;
    @track currentStage;
    @track gmpCall;
    @track seInternalHandoffComplete;
    @track dealSheetAddedAccount;
    @track ifPartnerOppIncludedPartnerGMP;
    @track successMessagePerButton;


    @track showSubmitButton = false;
    @track showReviewMsg = false;
    @track showSEReadOnlyPanel= false;
    @track stages;
    @track showMainPanel = false;
    @track isLoading = false;
    @api buttonLabel = this.label.CompleteStageChange;
     @api buttonLocation ='Top';
    @track stageFieldsList;
    @track selectedStage;
    @track showStepsEditPanel = false;
    @track showConfirmPage = false;
    @track showSeReengagePopUp = false;
    @track showMarasCompleteButton = false;
    @track showReassignButton = false;
    @track showSEReengagementnButton = false;
    @track isCSMStage = false;
    @track isSEStage = false;
    errorMessage;
    isError = false;
    @track customerLinkedGPP1;
    @track customerGPPId;
    @track CAOwnerisCSM;
    @track showFailedButton= false;
    @track disabledFailedButton = true;
    @track showNotesPopUpToMoveFailed = false;

    userId = Id;
    profileName = ProfileName;
    NAME_FIELD = NAME_FIELD;
    userProfileName;
    userName;

    @track showOutPutFields = false;


    myObjectApiName = CNAAdoption_OBJECT;
    @track isModalOpen = false;
    @track showSEPanel = false;
    @track showCSMPanel = false;
    @track showPathSection = true;
    
    @track showSEDelayedAdoptionPanel = false;
    @track showSendSEReengagementPanel = false;
    @track showCsmAdoptionComplete = false;
    @track showCsmAdoptionSuccessful = false;
    @track showOnboarded = false;
  

    @track selectedStageFrmPath;
    @track selectedStageDetails = {};
    @track showButton = false;
    @track showPercentageBar = false;
    @track percentageValue = false;
    @track disabledSubmitButton = true;
    @track hasProfAddedtoGpp;
    @track addedToGPP;
    @track seReEngagementStatus;
    @track csmDelayedAdoptionStatus;
    @track seReassignmentNotesByCSM;
    @track seReEngagementtNotesByCSM;
    @track csmDelayedAdoptionNotesByCSM;
    @track seReEngagementStatus;
    @track seReEngagementReason;
    //@track seReEngagementAtmp;
    @track previousStageValue;
    @track seFailedstageNoteBySE;
    @track csmDelayedReason;
    //@track csmDelayedtNotesByCSM; 
    @track csmAdoptionStatus;
    
    //@track seReEngagementButtonClicked = false;



    @track reAssignmentNoteValue ="";
    //@track reAssignmentErrorMessage = "You haven't provide any re-assigment notes yet. Please provide and submit again!" ;
    @track reAssignmentNoteValueValidity = false;

    @track seReengagementNoteValue ="";
    //@track seReengagementerrorMessage = "You haven't provide any re-assigment notes yet. Please provide and submit again!" ;
    @track seReengagementNoteValueValidity = false;
    @track isSeReEngagementStage = false;
    @track isSeAdoptionStage = false;
    @track isCSMAdoptionStage = false;
    @track isCSMDelayedStage = false;
    @track isOnboardedStage = false;
    @track showDelayedAdoptionPopUP = false;
    @track csmDelayedAdoptionNoteValueValidity = false;
    @track csmDelayedAdoptionNoteValue ="";

    @track seFailedNoteValueValidity = false;
    @track seFailedNoteValue ="";
    @track reengagementAttemptCounter = 0;
    @track seReengagementAttempt;
    @track csmDelayedAttemptCounter = 0;
    @track seReEngagementNotesByWire;
    @track csmDelayedAdoptionNotesByWire;
    @track showErrorMessages = false;



    fields;
    SEReworkNeeded = SEReworkNeeded;
    //userId = userName;
    //customerLinkedGPP =customerLinkedGPP;
    OwnerId =OwnerId;
    SEOwner = SEOwner;
    CSMOwner =CSMOwner;
    sendToCSMReview=sendToCSMReview;
    csmAdoptionNotes = csmAdoptionNotes;
    seAdoptionNotes =seAdoptionNotes;
    seAssignmentNotes =seAssignmentNotes;
    seReEngagementNotesbyCSMField=seReEngagementNotesbyCSMField;
    csmDelayedAdoptionNotesbyCSMField =csmDelayedAdoptionNotesbyCSMField;
    
    seReengagementAttemptField = seReengagementAttemptField;
    csmDelayedAttemptField = csmDelayedAttemptField;
    csmDelayedAdoptionNotes =csmDelayedAdoptionNotes;
    seReEngagementNotes = seReEngagementNotes;
    isEdoptionComplete =isEdoptionComplete;
    isSeReengagementComplete = isSeReengagementComplete;
    isCSMAdoptionCompleted = isCSMAdoptionCompleted;
    
  
  accountRecordTypeId;
   error;
   wiredCnaRecordsResult;

    @wire(getRelatedCnaRecord , { accId: '$recordId' })
    wiredCnaRecords( result ){
      this.wiredCnaRecordsResult=result;
      console.log('stringify1>>>>>>>>>',JSON.stringify(result.data));
      if (result.data) {
        this.data  =  result.data;
        this.cnaRecordId = result.data.Id;
        this.currentStage=result.data.Stage__c;
        //console.log('Stage__c1>>>>>>>>>',JSON.stringify(result.data.Stage__c.value));
        //console.log('Stage__c2>>>>>>>>>',JSON.parse((JSON.stringify(result.data.Stage__c))));
        console.log('in this.Stage__c>>>>>',result.data.Stage__c );
        this.gmpCall=result.data.SE_GMP_Call_Scheduled__c;
        this.seInternalHandoffComplete  =result.data.SE_Internal_Handoff_Complete__c;
        this.dealSheetAddedAccount  =result.data.Deal_sheet_added_to_the_account__c;
        this.ifPartnerOppIncludedPartnerGMP =result.data.If_Partner_Opp_Included_Partner_on_GMP__c;
        

        this.customerLinkedGPP1 = this.label.GPPBaseURL+" "+result.data.Account__r.GPP_Client_Id__c;
        this.customerGPPId = result.data.Account__r.GPP_Client_Id__c;
        this.seReassignmentNotesByCSM = result.data.Re_assignment_Note__c;
        this.seFailedstageNoteBySE = result.data.Notes__c;
       
        

        this.hasProfAddedtoGpp = result.data.Has_professional_to_add__c;
        this.addedToGPP = result.data.Added_to_GPP__c;
        this.csmAdoptionStatus = result.data.CSM_Adoption_Status__c;

        this.seReEngagementtNotesByCSM = result.data.SE_Re_Engagement_Notes_by_CSM__c;

        this.seReEngagementStatus = result.data.Re_Engagement_Status__c;
        this.seReEngagementReason = result.data.Reengagement_Reason__c;
        //this.seReEngagementAtmp = result.data.Reengagement_Attempt__c;
        this.previousStageValue  =result.data.Previous_Stage__c;

        this.csmDelayedAdoptionStatus = result.data.Delayed_Adoption_Status__c;
        this.csmDelayedAdoptionNotesByCSM = result.data.Delayed_Adoption_Notes_by_CSM__c;

        console.log('in this.Follow_up_Count__c>>>>>',result.data.Follow_up_Count__c );
        if(result.data.Reengagement_Attempt__c !== undefined && result.data.Reengagement_Attempt__c !== null && result.data.Reengagement_Attempt__c !== NaN){
          this.reengagementAttemptCounter = result.data.Reengagement_Attempt__c;  
        }
        if(result.data.Follow_up_Count__c !== undefined && result.data.Follow_up_Count__c !== null && result.data.Follow_up_Count__c !== NaN){
          this.csmDelayedAttemptCounter  =  result.data.Follow_up_Count__c;  
        } 
        this.csmDelayedReason = result.data.Delay_Reason__c;
        this.seReEngagementNotesByWire = result.data.Re_Engagement_Notes__c;
        this.csmDelayedAdoptionNotesByWire = result.data.Delayed_Adoption_Notes__c;
       
        console.log('in this.seReEngagementStatus>>>>>',this.seReEngagementStatus);
        

        this.showMainPanel = true;
        this.error = undefined;

        if(result.data.OwnerId === result.data.CSM_Owner__c){
          this.CAOwnerisCSM = true;
        }
        if(result.data.OwnerId === result.data.CSM_Owner__c
           && (this.currentStage === this.label.SEAdoption)){
  console.log('in reivew3>>>>>');
  this.showReviewMsg = true;
}
    } else if (result.error) {
      this.isError = true;
      this.errorMessage = result.error.message;
    }
    }

    /*wiredCnaRecords({ error, data }) {
        console.log('stringify1>>>>>>>>>',JSON.stringify(data));
       
        if (data) {
            this.data  =  data;
            this.cnaRecordId = data.Id;
            this.currentStage=data.Stage__c;
            this.gmpCall=data.SE_GMP_Call_Scheduled__c;
            this.customerLinkedGPP1 = this.label.GPPBaseURL+" "+data.Account__r.GPP_Client_Id__c;
            this.customerGPPId = data.Account__r.GPP_Client_Id__c;
            this.showMainPanel = true;
            this.error = undefined;
            if(data.OwnerId === data.CSM_Owner__c
               && (this.currentStage === this.label.SEAdoption) && (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)){
      console.log('in reivew3>>>>>');
      this.showReviewMsg = true;
    }
        } else if (error) {
          this.isError = true;
          this.errorMessage = error.message;
        }
        
    }*/
    // current user details
    @wire(getRecord, { recordId: Id, fields: [ProfileName,NAME_FIELD] })
    userDetails({ error, data }) {
      if (error) {
        this.isError = true;
      this.errorMessage = error.message;
    } else if (data) {
      if (data.fields.Profile.value != null) {
        this.userProfileName = data.fields.Profile.value.fields.Name.value;
        this.userName = data.fields.Name.value;
    }
      }
    }
// stage details by custom meta
   @wire(getStageNames)
   stageDetails({ error, data }) {
     if (data) {
       this.stages = data;
       this.error = undefined;
    } else if (error) {
      this.isError = true;
      this.errorMessage = error.message;
    }
   }

  /*@wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: CNA_STAGE })
   picklistResults({ error, data }) {
     if (data) {
       this.stages = data.values;
       this.error = undefined;
    } else if (error) {
      this.isError = true;
      this.errorMessage = error.message;
    }
   }*/
   
   handleOnLoad(event){
     
    if(JSON.stringify(event.detail.records[this.cnaRecordId].fields.OwnerId) === JSON.stringify(event.detail.records[this.cnaRecordId].fields.CSM_Owner__c)){
      this.CAOwnerisCSM = true;
    }
    if((JSON.stringify(event.detail.records[this.cnaRecordId].fields.OwnerId) === JSON.stringify(event.detail.records[this.cnaRecordId].fields.CSM_Owner__c))
     && (this.currentStage === this.label.SEAdoption)){
      console.log('in reivew3>>>>>');
      this.showReviewMsg = true;
    }
    if(JSON.stringify(event.detail.records[this.cnaRecordId].fields.Previous_Stage__c) !== null)
    {
      //this.previousStageValue =JSON.stringify(event.detail.records[this.cnaRecordId].fields.Previous_Stage__c);
    }
   }

  handleStageClick(event) {
    this.apexRefreshLoad();
    this.isLoading = true;
    this.showButton = false;
    this.showConfirmPage = false;
    this.showSeReengagePopUp = false;
    this.isCSMStage = false;
    this.showErrorMessages = false;
    this.selectedStage = event.target.value;
    window.setTimeout(() => {
      this.handleStageFieldsLoad();
       
    }, 1500);
    
    
 }
async handleStageFieldsLoad() {
   
  console.log('selectedStage>>>>>'+this.selectedStage);
      try {
        this.stageFieldsList='';
        this.stageFieldsList = await getStageFieldsLoad({stageName: this.selectedStage });
        this.isLoading = false;
        console.log('stageFieldsList>>>>>'+this.stageFieldsList);
        console.log('stageFieldsList Stage__c >>>>>'+this.stageFieldsList.Stage__c);
        
        this.error = undefined;
       
    } catch (error) {
      console.log('error msg>>>>>'+this.error.message);
      this.isError = true;
      this.errorMessage = error.message;
    }
     
    console.log('currentStage >>>>>'+this.currentStage);
    console.log('CAOwnerisCSM >>>>>'+this.CAOwnerisCSM);
    console.log('this.userProfileName'+this.userProfileName);
    console.log('this.userName'+this.userName);
    console.log('this.selectedStage  '+this.selectedStage);
    //Button visibility
    //if(this.selectedStage === this.currentStage){
      //this.showButton = true;
    //}
    //SE Adoption Stage view
    console.log('this.gmpCall>>>>'+this.gmpCall);
    if(this.gmpCall && (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New) && (this.currentStage === this.label.SEAdoption && this.selectedStage === this.currentStage)){
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = true;
      this.isSEStage = true;
      this.isSeAdoptionStage = true;
      this.showButton = false;
      console.log('SE GMP');
    }
    else if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)&& (this.currentStage === this.label.SEAdoption && this.selectedStage === this.currentStage)){   
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = false;
      this.isSEStage = true;
      this.isSeAdoptionStage = true;
      this.showButton = true;
      console.log('SE Adoption');

    }// CSM Adoption stage view
    else if(this.addedToGPP && this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.CSMAdoption && this.selectedStage === this.currentStage)){
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = true;
      this.isCSMStage = true;
      this.showSEReengagementnButton = true;
      this.isCSMAdoptionStage = true;
      this.showButton = false;
      
    }
    else if(this.userProfileName === this.label.CSMProfile && (this.currentStage === this.label.CSMAdoption && this.selectedStage === this.currentStage)){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = false;
      this.showOutPutFields = false;
      this.isCSMStage = true;
      this.showSEReengagementnButton = true;
      this.isCSMAdoptionStage = true;
      this.showButton = true;
    }
    else if(this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.SEAdoption && this.selectedStage === this.currentStage)){  
      this.showStepsEditPanel = false;    
      this.showOutPutFields = true;
      this.isSeAdoptionStage = true;
      this.showSEReengagementnButton = false;
      this.isSEStage = true;
      this.showSEReadOnlyPanel = true;
      if(this.CAOwnerisCSM === true){
        
        this.showMarasCompleteButton = true;
        this.showReassignButton = true;
      } 
    }// Se Re engagement stage view
    else if(this.seReEngagementStatus && this.seReEngagementReason && (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)&& (this.currentStage === this.label.SE_Re_Engagement && this.selectedStage === this.currentStage)){   
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = true;
      this.isSEStage = true;
      this.isSeReEngagementStage = true;
      this.showButton = false;
      this.showOutPutFields = false;
      this.showFailedButton = true;
      this.disabledFailedButton = true;
    }
    else if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)&& (this.currentStage === this.label.SE_Re_Engagement && this.selectedStage === this.currentStage)){   
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = false;
      this.isSEStage = true;
      this.isSeReEngagementStage = true;
      this.showButton = true;
      this.showOutPutFields = false;
      this.showFailedButton = true;
      this.disabledFailedButton = true;
    }// delayed adoption stage view
    else if(this.csmDelayedAdoptionStatus && this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.selectedStage === this.currentStage)){
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = true;
      this.isCSMStage = true;
      this.showSEReengagementnButton = true;
      this.isCSMDelayedStage = true;
      this.showButton = false;
      
    }
    else if(this.userProfileName === this.label.CSMProfile && (this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.selectedStage === this.currentStage)){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = true;
      this.showSEReadOnlyPanel = false;
      this.showOutPutFields = false;
      this.isCSMStage = true;
      this.showSEReengagementnButton = true;
      this.isCSMDelayedStage = true;
      this.showButton = true;
    }//CSM can move to Delayed directly
    else if(this.userProfileName === this.label.CSMProfile && this.currentStage === this.label.CSMAdoption && this.selectedStage === this.label.CSM_SE_Delayed_Adoption){   
      this.showDelayedAdoptionPopUP = true;
    }
    else{
          this.showStepsEditPanel = false;
         this.showSEReadOnlyPanel = false;
         this.showOutPutFields = true;
      
          if(this.selectedStage === this.label.CSM_SE_Delayed_Adoption){
            this.isCSMDelayedStage = true;
            this.isSeReEngagementStage = false;
            this.isCSMAdoptionStage = false;
            this.isSeAdoptionStage = false;
          }
          else if(this.selectedStage === this.label.CSMAdoption){
            this.isCSMAdoptionStage = true;
            this.isSeReEngagementStage = false;
            this.isCSMDelayedStage = false;
            this.isSeAdoptionStage = false;
          }
          else if(this.selectedStage === this.label.SEAdoption){
            this.isSeAdoptionStage = true;
            this.isSeReEngagementStage = false;
            this.isCSMDelayedStage = false;
            this.isCSMAdoptionStage = false;
             
          }
          else if(this.selectedStage === this.label.SE_Re_Engagement){
            this.isSeReEngagementStage = true;
            this.isCSMDelayedStage = false;
            this.isCSMAdoptionStage = false;
            this.isSeAdoptionStage = false;
          }
          else if(this.selectedStage === this.label.FailedStage){
            this.isSeReEngagementStage = false;
            this.isCSMDelayedStage = false;
            this.isCSMAdoptionStage = false;
            this.isSeAdoptionStage = false;
          }
    
    
      //this.showStepsEditPanel = false;
      //this.showSEReadOnlyPanel = false;
      this.showMarasCompleteButton = false;
      this.showButton = false;
      this.showSEReengagementnButton = false;
      this.isSEStage = false;
      this.isCSMStage = false;
      this.showReassignButton = false;
      this.showMarasCompleteButton = false;
    }




/*
    if(this.gmpCall && (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New) && (this.currentStage === this.label.SEAdoption && this.selectedStage === this.currentStage)){
        this.showSEReadOnlyPanel = true;
        this.isSEStage = true;
       
       
    }
    else if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New) && (this.currentStage === this.label.SE_Re_Engagement && this.selectedStage === this.currentStage)){
      this.showSEReadOnlyPanel = true;
      this.isSEStage = true;
     
     
  }
    else if(this.addedToGPP && this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.CSMAdoption && this.selectedStage === this.currentStage)){
      this.showSEReadOnlyPanel = true;
      this.isCSMStage = true;
      
    }
    else if(this.selectedStage === this.currentStage){
      this.showButton = true;
    }
     
    if(this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.SEAdoption && this.selectedStage === this.currentStage)){  
      this.showStepsEditPanel = false;    
      this.showOutPutFields = true;
      this.showSEReengagementnButton = false;
      //this.showMarasCompleteButton = true;
      //this.showReassignButton = true;
      if(this.CAOwnerisCSM === true){
        this.showMarasCompleteButton = true;
        this.showReassignButton = true;
      }
     
       
      
    }
    else if(this.userProfileName === this.label.CSMProfile && this.selectedStage === this.label.CSMAdoption){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = true;
       
      this.showOutPutFields = false;
      this.isCSMStage = true;
      if(this.selectedStage === this.currentStage){
        this.showSEReengagementnButton = true;
      }

    }
    // start for delayed and se reengagement :

    else if(this.userProfileName === this.label.CSMProfile && this.selectedStage === this.label.SE_Re_Engagement){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = false;
      this.showSEReadOnlyPanel = false;
      this.showOutPutFields = true;
      //this.isCSMStage = true;
       
    }

    else if(this.userProfileName === this.label.CSMProfile && this.selectedStage === this.label.Onboarded){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = true;
      this.showSEReengagementnButton = false;
      this.showOutPutFields = false;
      //this.isCSMStage = true;
      this.showSEReadOnlyPanel = false;
      if(this.selectedStage === this.currentStage){
        this.showSEReengagementnButton = true;
      }

    }
    else if(this.userProfileName === this.label.CSMProfile && this.selectedStage === this.label.CSM_SE_Delayed_Adoption){   
      this.showMarasCompleteButton = false;
      this.showReassignButton = false;
      this.showStepsEditPanel = true;
      this.showSEReengagementnButton = false;
      this.showOutPutFields = false;
      this.showSEReadOnlyPanel = false;
      //this.isCSMStage = true;
      if(this.selectedStage === this.currentStage){
        this.showSEReengagementnButton = true;
      }

    }//end 

    else if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)&& this.selectedStage === this.label.SEAdoption){   
      this.showStepsEditPanel = true;
      //this.showSubmitButton = true;
      this.showOutPutFields = false;
      this.isSEStage = true;

    }
    else if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New) && this.selectedStage === this.label.CSMAdoption){   
       
      this.showStepsEditPanel = false;
      this.showOutPutFields = true;

    }else{   
      this.showMarasCompleteButton = false;
      this.showButton = false;
      this.showStepsEditPanel = false;
      this.showOutPutFields = true;
      this.showSEReengagementnButton = false;
    }     
    */
     
}

handleCancelClick(){
  this.showStepsEditPanel = false;
}
handleCloseClick(){
  this.showConfirmPage = false;
  this.showSeReengagePopUp = false;
  this.showDelayedAdoptionPopUP = false;
  this.showNotesPopUpToMoveFailed = false;
}
closeModal(){
  this.showConfirmPage = false;
  this.showSeReengagePopUp = false;
  this.showDelayedAdoptionPopUP = false;
  this.showNotesPopUpToMoveFailed = false;
}


onClickOfSubmitButton(){
  console.log('onClickOfSubmitButton>>>>>');
  
  if(this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New){
    if(this.currentStage === this.label.SEAdoption){
      let gmpCallData = this.template.querySelector(`lightning-input-field[data-name=SE_GMP_Call_Scheduled__c]`).value;
      let internalHandOff = this.template.querySelector(`lightning-input-field[data-name=SE_Internal_Handoff_Complete__c]`).value;
      //let deelSheetData = this.template.querySelector(`lightning-input-field[data-name=Deal_sheet_added_to_the_account__c]`).value;
      let partnerOppData = this.template.querySelector(`lightning-input-field[data-name=If_Partner_Opp_Included_Partner_on_GMP__c]`).value;
      if(gmpCallData  === 'Yes' && internalHandOff === 'Yes' &&  (partnerOppData === 'Yes' || partnerOppData === 'No' || partnerOppData === 'N/A')){
        //const inputField = this.template.querySelector('.slds-hidden');
        //inputField.value=true;
        this.successMessagePerButton=this.label.successMsgSubmit;
        console.log('nputField.textContent>>>>>');
        this.template.querySelectorAll('.slds-hidden').forEach(element => {
          console.log(' fieldName >>>>>',element.fieldName);
          if (element.fieldName === 'Send_To_CSM_Review__c'){
            element.value = true;
          }
        });
      }
    }
    if(this.currentStage === this.label.SE_Re_Engagement && this.template.querySelector(`lightning-input-field[data-name=Re_Engagement_Status__c]`) !== null 
    && this.template.querySelector(`lightning-input-field[data-name=Reengagement_Reason__c]`) !== null
     ){
    let seReEngagementStatus = this.template.querySelector(`lightning-input-field[data-name=Re_Engagement_Status__c]`).value;
    this.successMessagePerButton=this.label.successMsgSubmit;
    if(seReEngagementStatus  === this.label.Successful){
      this.template.querySelectorAll('.slds-hidden').forEach(element => {
        if (element.fieldName === 'Stage__c'){
          console.log('this.previousStageValue1 >>>>>',this.previousStageValue);
          if(this.previousStageValue !== null && this.previousStageValue !=='' && this.previousStageValue !== 'undefined'){
            //element.value =this.previousStageValue;
          }
        }
        if (element.fieldName === 'Reengagement_Attempt__c'){
          element.value = this.reengagementAttemptCounter;
         }
         if (element.fieldName === 'Is_SE_Re_Engagement_Complete__c'){
          element.value = 'Yes';
         }

        
      }); 
    }
  }
}

  if(this.userProfileName === this.label.CSMProfile){
    if(this.currentStage === this.label.CSMAdoption){
       //let adoptionSucData = this.template.querySelector(`lightning-input-field[data-name=Adoption_Successful_date_updated__c]`).value;
    let adoptionSucData = this.template.querySelector(`lightning-input-field[data-name=Adoption_Successful_date__c]`).value;
    let hasProfAdded = this.template.querySelector(`lightning-input-field[data-name=Has_professional_to_add__c]`).value;
    let addedToGP = this.template.querySelector(`lightning-input-field[data-name=Added_to_GPP__c]`).value;
    let adoptionStatus = this.template.querySelector(`lightning-input-field[data-name=CSM_Adoption_Status__c]`).value;
    var today = new Date();
    console.log('adoptionSucData()>>>>>',adoptionSucData);
    if(hasProfAdded === 'Yes' &&  addedToGP === 'Yes' && adoptionSucData !==null && adoptionStatus === this.label.CSMAdoptionSucStatus){
      this.successMessagePerButton=this.label.successMsgSubmit;
      this.template.querySelectorAll('.slds-hidden').forEach(element => {
        if (element.fieldName === 'Stage__c'){
          element.value = this.label.Onboarded;
        }
        if (element.fieldName === 'Is_AP_CSM_Adoption_Required__c'){
          element.value = 'Yes';
        }
        
      });
    }
    }
    if(this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.template.querySelector(`lightning-input-field[data-name=Delayed_Adoption_Status__c]`) !== null 
    ){
      let csmDelayedStatus = this.template.querySelector(`lightning-input-field[data-name=Delayed_Adoption_Status__c]`).value;
      this.successMessagePerButton=this.label.successMsgSubmit;
      if(csmDelayedStatus  === this.label.Successful){
        this.template.querySelectorAll('.slds-hidden').forEach(element => {
           
          //if (csmDelayedStatus  === this.label.Successful && element.fieldName === 'Stage__c'){
            //element.value = this.label.CSMAdoption;
            //}
          if (element.fieldName === 'Follow_up_Count__c'){
            element.value = this.csmDelayedAttemptCounter;
           }
           if (element.fieldName === 'Is_CSM_Adoption_Complete__c'){
            element.value = 'Yes';
           }
        }); 
    }
    }

  //this.disabledSubmitButton = true;
}
}
onClickOfSaveButton(){
  this.successMessagePerButton=this.label.CASuccessMsg;

  if(this.currentStage === this.label.CSMAdoption){
    this.template.querySelectorAll('.slds-hidden').forEach(element => {
     if (element.fieldName === 'Is_AP_CSM_Adoption_Required__c'){
      element.value = 'No';
     }
  }); 
  }
  if(this.currentStage === this.label.CSM_SE_Delayed_Adoption){
    this.template.querySelectorAll('.slds-hidden').forEach(element => {
    if (element.fieldName === 'Follow_up_Count__c'){
      element.value = this.csmDelayedAttemptCounter;
     }
     if (element.fieldName === 'Is_CSM_Adoption_Complete__c'){
      element.value = 'No';
     }
  }); 
  }
  if(this.currentStage === this.label.SE_Re_Engagement){
    this.template.querySelectorAll('.slds-hidden').forEach(element => {
      if (element.fieldName === 'Reengagement_Attempt__c'){
        element.value = this.reengagementAttemptCounter;
       }
       if (element.fieldName === 'Is_SE_Re_Engagement_Complete__c'){
        element.value = 'No';
       }
    }); 
  }

  console.log('onClickOfSaveButton>>>>>');
  
}
 handleOnChange(){
  this.disabledSubmitButton = true;
  console.log('handleOnChange>>>>>',this.userProfileName,this.currentStage);
  if(this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New){
  if(this.currentStage === this.label.SEAdoption && this.template.querySelector(`lightning-input-field[data-name=SE_GMP_Call_Scheduled__c]`) !== null && this.template.querySelector(`lightning-input-field[data-name=SE_Internal_Handoff_Complete__c]`) !==null
  && this.template.querySelector(`lightning-input-field[data-name=If_Partner_Opp_Included_Partner_on_GMP__c]`)  !==null){
    console.log('handleOnChange SE adoption>>>>>');
    let gmpCallData = this.template.querySelector(`lightning-input-field[data-name=SE_GMP_Call_Scheduled__c]`).value;
    let internalHandOff = this.template.querySelector(`lightning-input-field[data-name=SE_Internal_Handoff_Complete__c]`).value;
    let partnerOppData = this.template.querySelector(`lightning-input-field[data-name=If_Partner_Opp_Included_Partner_on_GMP__c]`).value;
    if(gmpCallData  === 'Yes' && internalHandOff === 'Yes' && (partnerOppData === 'Yes' || partnerOppData === 'No' || partnerOppData === 'N/A')){
      this.disabledSubmitButton = false;
    }
  }
  if(this.currentStage === this.label.SE_Re_Engagement && this.template.querySelector(`lightning-input-field[data-name=Re_Engagement_Status__c]`) !=null 
  && this.template.querySelector(`lightning-input-field[data-name=Reengagement_Reason__c]`) !==null){
    console.log('handleOnChange SE SE_Re_Engagement>>>>>');
    let seReEngagementStatus = this.template.querySelector(`lightning-input-field[data-name=Re_Engagement_Status__c]`).value;
    let seReEngagementReason = this.template.querySelector(`lightning-input-field[data-name=Reengagement_Reason__c]`).value;
    console.log('handleOnChange SE SE_Re_Engagement>>>>>14',this.template.querySelector('.sfdcSENotes').value);
    let seReEngagementtNotes = this.template.querySelector('.sfdcSENotes').value;
    //let seReEngdAttemptCount = this.template.querySelector('.reengagementAttemptCounter').value;
    console.log('handleOnChange SE seReEngdAttemptCount>>>>>',seReEngagementtNotes,this.reengagementAttemptCounter);
    //if(seReEngagementStatus  === this.label.Successful && seReEngagementReason !== '' && ( seReEngagementtNotes !== 'undefined' && seReEngagementtNotes !='' && seReEngagementtNotes !=null) && this.reengagementAttemptCounter >0){
      if(seReEngagementStatus  === this.label.Successful){
        this.disabledSubmitButton = false;
        this.showFailedButton = true;
        this.disabledFailedButton = true;
      }
      else if(seReEngagementStatus  === this.label.FailedStage){
        this.disabledSubmitButton = true;
        this.showFailedButton = true;
        this.disabledFailedButton = false;
      }
      else{
        this.disabledSubmitButton = true;
        this.showFailedButton = true;
        this.disabledFailedButton = true;
      }
  }
  }
  if(this.userProfileName === this.label.CSMProfile){
    if(this.currentStage === this.label.CSMAdoption && this.template.querySelector(`lightning-input-field[data-name=Adoption_Successful_date__c]`) !== null
     && this.template.querySelector(`lightning-input-field[data-name=Has_professional_to_add__c]`) !== null
     && this.template.querySelector(`lightning-input-field[data-name=Added_to_GPP__c]`) !== null
     && this.template.querySelector(`lightning-input-field[data-name=CSM_Adoption_Status__c]`) !== null){
      console.log('handleOnChange CSM< adoption>>>>>');
    let adoptionSucData = this.template.querySelector(`lightning-input-field[data-name=Adoption_Successful_date__c]`).value;
    console.log('adoptionSucData CSM< adoption>>>>>',adoptionSucData);
    let hasProfAdded = this.template.querySelector(`lightning-input-field[data-name=Has_professional_to_add__c]`).value;
    let addedToGP = this.template.querySelector(`lightning-input-field[data-name=Added_to_GPP__c]`).value;
    let adoptionStatus = this.template.querySelector(`lightning-input-field[data-name=CSM_Adoption_Status__c]`).value;
    var today = new Date();
    if(hasProfAdded === 'Yes' &&  addedToGP === 'Yes' && adoptionStatus=== this.label.CSMAdoptionSucStatus && adoptionSucData !==null){
      this.disabledSubmitButton = false;
    }
}
if(this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.template.querySelector(`lightning-input-field[data-name=Delayed_Adoption_Status__c]`) !=null 
){
    console.log('handleOnChange CSM_SE_Delayed_Adoption >>>>>',this.csmDelayedAttemptCounter >0);
    let csmDelayedtStatus = this.template.querySelector(`lightning-input-field[data-name=Delayed_Adoption_Status__c]`).value;
    //let csmDelayedReason = this.template.querySelector(`lightning-input-field[data-name=Delay_Reason__c]`).value;
    //let csmDelayeNotes = this.template.querySelector('.sfdcDelayed').value;
    //let delayedAttemptCount = this.template.querySelector('.csmDelayedAttemptCounter').value;
    //if(csmDelayedtStatus  === this.label.Successful || csmDelayedtStatus  === this.label.Failed_Status && csmDelayedReason !== '' && (csmDelayeNotes !=='' && csmDelayeNotes !=='undefined' && csmDelayeNotes!== null ) && this.csmDelayedAttemptCounter >0){
    if(csmDelayedtStatus  === this.label.Successful){
    this.disabledSubmitButton = false;
    }
  }
}
}
handleSubmit() {
  this.isLoading = true;
  const allValid = [
    ...this.template.querySelectorAll('lightning-input'),
].reduce((validSoFar, inputCmp) => {
    inputCmp.reportValidity();
    return validSoFar && inputCmp.checkValidity();
}, true);
if (!allValid) {
  console.log('am in handleSubmit IF>>>>>');
    return;
}else{
  this.showErrorMessages = true;
  console.log('am in handleSubmit ELSE>>>>>');
}
  
}

handleSuccess() {
  const event = new ShowToastEvent({
    title: this.label.SuccessTitle,
    message: this.successMessagePerButton,
    variant: 'success',
    mode: 'dismissable'
});
this.isLoading = false;
console.log('this.disabledSubmitButton>>>>>'+this.disabledSubmitButton);
// if(!this.disabledSubmitButton){
//   this.showStepsEditPanel = true;
// }else{
this.showStepsEditPanel = false;
window.location.reload();
//}
this.successMessagePerButton='';
this.dispatchEvent(event);

}

handleError() {
  //this.showErrorMessages = true;
  this.isLoading = false;
  
  //console.log('hadleError>>>>>', event.detail)
   /* 
  const event = new ShowToastEvent({
   title: this.label.CAErrorMsg,
    message: error.body.output.errors[0].message,
    variant: 'error',
    mode: 'dismissable'
});
this.isLoading = false;
this.dispatchEvent(event);*/

}
handleEditClick (){
  this.showSEReadOnlyPanel = false;
  this.showStepsEditPanel = true;
  //this.onClickOfSaveButton();

  this.showButton = true;
  console.log('gmpCallData>>>>>' ,this.gmpCall , this.seInternalHandoffComplete , this.ifPartnerOppIncludedPartnerGMP);
  if((this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New) && this.currentStage === this.label.SEAdoption 
  
   && this.gmpCall === 'Yes' && this.seInternalHandoffComplete === 'Yes' && (this.ifPartnerOppIncludedPartnerGMP !== '' && !this.ifPartnerOppIncludedPartnerGMP !== 'Undefined'
   && this.ifPartnerOppIncludedPartnerGMP !== null
   )
  ){ console.log('gmpCallData>>>>>' ,this.gmpCall);
    
      this.disabledSubmitButton = false;
    
  }
if(this.addedToGPP === 'Yes' &&  this.hasProfAddedtoGpp === 'Yes' && this.csmAdoptionStatus === this.label.CSMAdoptionSucStatus && this.userProfileName ===  this.label.CSMProfile && (this.currentStage === this.label.CSMAdoption && this.selectedStage === this.currentStage)
  ){
    this.disabledSubmitButton = false;
  }
  console.log('seReEngagementStatu edit blcok>>>>>',this.seReEngagementStatus + this.seReEngagementReason  ,this.seReEngagementNotesByWire ,this.reengagementAttemptCounter);
  //if(this.seReEngagementStatus === this.label.Successful &&  this.seReEngagementReason !== '' && (this.seReEngagementNotesByWire !==undefined && this.seReEngagementNotesByWire !=='')&& this.reengagementAttemptCounter !=='' 
  //&& (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)  && (this.currentStage === this.label.SE_Re_Engagement && this.selectedStage === this.currentStage)
  //){
    if(this.seReEngagementStatus === this.label.Successful && (this.userProfileName === this.label.SalesProfile || this.userProfileName === this.label.Sales_Management_New)  && (this.currentStage === this.label.SE_Re_Engagement && this.selectedStage === this.currentStage)
    ){

    this.disabledSubmitButton = false;
  }
  //if(this.csmDelayedAdoptionStatus === this.label.Successful &&  this.csmDelayedReason !== '' && (this.csmDelayedAdoptionNotesByWire  !==undefined && this.csmDelayedAdoptionNotesByWire !=='') && this.csmDelayedAttemptCounter !=null
 // && this.userProfileName === this.label.CSMProfile && (this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.selectedStage === this.currentStage)
  //){

  if(this.csmDelayedAdoptionStatus === this.label.Successful && this.userProfileName === this.label.CSMProfile && (this.currentStage === this.label.CSM_SE_Delayed_Adoption && this.selectedStage === this.currentStage)
  ){
    this.disabledSubmitButton = false;
  }
  
}
showProptWindow(){
  //this.showOutPutFields = false;
  this.showConfirmPage = true;
  
}
showNotePopUpForFailed(){
  this.showNotesPopUpToMoveFailed = true;
}
showSeReengagePopUp2(){
  console.log('showSeReengagePopUp>>>>>>');
  this.showSeReengagePopUp = true;
}
isInputValid() {
  let isValid = true;
  let inputFields = this.template.querySelectorAll('.validatedSeReassign');
  console.log('inputFields>>>>>',inputFields);
  inputFields.forEach(inputField => {
    console.log('for inputFields>>>>>',inputField);
      if(!inputField.checkValidity()) {
          inputField.reportValidity();
          isValid = false;
      }
  });
  return isValid;
}

  handleReassignClick(event){
    console.log('handleReassignClick1>>>>>');
    if(this.isInputValid()){
      var today = new Date();
    event.preventDefault();
    this.isLoading = true;
    this.showConfirmPage = false;
    const fields = {};
    fields['Id'] = this.cnaRecordId;  
    fields['ReassignToSe__c'] = this.label.CAYes;  
    if(this.seReassignmentNotesByCSM === '' || this.seReassignmentNotesByCSM === undefined){
      fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName +"\n" + this.template.querySelector('.validatedSeReassign').value;  
    }else{
      fields['Re_assignment_Note__c'] =  today.toISOString().substring(0, 10)+"-"+JSON.parse(this.userName).value +"\n"+this.template.querySelector('.validatedSeReassign').value +"\n"+this.seReassignmentNotesByCSM; 
    }
    console.log('fields>>>>>',fields);
    const recordInput = { fields };
    updateRecord(recordInput)
    .then(() => {
        this.dispatchEvent(
            new ShowToastEvent({
                title: this.label.CADone,
                message: this.label.Re_AssignSucMsg,
                variant: 'success'
            })
        );
        
    })
    .catch(error => {
        console.error(' Error updating record ', error);
        this.dispatchEvent(
            new ShowToastEvent({
                title: this.label.CAErrorMsg,
                message: error.body.message,
                variant: 'error'
            })
        );
    })
    .finally(() => {
        this.isLoading = false;
        this.showReassignButton = false;
        this.showMarasCompleteButton = false;
        window.location.reload();
    });
  }
}
//reAssignmentNoteValidate start
reAssignmentNoteValidate() {
  const newValue = this.template.querySelector('lightning-input-rich-text').value;
  this.reAssignmentNoteValue = newValue;
  if (this.reAssignmentNoteValue === undefined || this.reAssignmentNoteValue === '') {
      this.reAssignmentNoteValueValidity = true;
  }
  else {
      this.reAssignmentNoteValueValidity = false;
  }
  
  return this.reAssignmentNoteValueValidity;
}
handleSeReassignClick(event){
  console.log('handleReassignClick1>>>>>');
  if(!this.reAssignmentNoteValidate()){
    console.log('this.reAssignmentNoteValueValidity>>>>>',this.reAssignmentNoteValueValidity);
  var today = new Date();
  event.preventDefault();
  this.isLoading = true;
  this.showConfirmPage = false;
  const fields = {};
  fields['Id'] = this.cnaRecordId;  
  fields['ReassignToSe__c'] = this.label.CAYes;  
  if(this.seReassignmentNotesByCSM === '' || this.seReassignmentNotesByCSM === undefined){
    //fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10) +"\n" + this.template.querySelector('.validatedSeReassign').value;  
    fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n" + this.reAssignmentNoteValue;  
  }else{
    //fields['Re_assignment_Note__c'] = this.seReassignmentNotesByCSM + "\n"+ today.toISOString().substring(0, 10) +"\n"+this.template.querySelector('.validatedSeReassign').value; 
    fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10) +"-" +this.userName  +"\n"+this.reAssignmentNoteValue +"\n"+this.seReassignmentNotesByCSM; 
  }
  console.log('fields>>>>>',fields);
  const recordInput = { fields };
  updateRecord(recordInput)
  .then(() => {
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CADone,
              message: this.label.Re_AssignSucMsg,
              variant: 'success'
          })
      );
     
  })
  .catch(error => {
      console.error(' Error updating record ', error);
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CAErrorMsg,
              message: error.body.message,
              variant: 'error'
          })
      );
  })
  .finally(() => {
      this.isLoading = false;
      this.showReassignButton = false;
      this.showMarasCompleteButton = false;
      window.location.reload();
      
  });
  }
}
//reAssignmentNoteValidate end


//SeReengagement  start
seReengagementNoteValidate() {
  const newValue = this.template.querySelector('lightning-input-rich-text').value;
  console.log('newValue>>>>>',newValue);
  this.seReengagementNoteValue = newValue;
  if (this.seReengagementNoteValue === undefined || this.seReengagementNoteValue === '') {
      this.seReengagementNoteValueValidity = true;
  }
  else {
      this.seReengagementNoteValueValidity = false;
  }
  console.log('newValue>2>>>>',this.seReengagementNoteValueValidity);
  return this.seReengagementNoteValueValidity;
}
handleSeReengagementClick(event){

  console.log('handleReassignClick1>>>>>');
  if(!this.seReengagementNoteValidate()){
    console.log('this.reAssignmentNoteValueValidity>>>>>',this.seReengagementNoteValueValidity);
  var today = new Date();
  event.preventDefault();
  this.isLoading = true;
  this.showSeReengagePopUp = false;
  const fields = {};
  fields['Id'] = this.cnaRecordId;  
  fields['Stage__c'] = this.label.SE_Re_Engagement;  
  if(this.seReEngagementtNotesByCSM === '' || this.seReEngagementtNotesByCSM === undefined){
    //fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10) +"\n" + this.template.querySelector('.validatedSeReassign').value;  
    fields['SE_Re_Engagement_Notes_by_CSM__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n" + this.seReengagementNoteValue;  
  }else{
    //fields['Re_assignment_Note__c'] = this.seReassignmentNotesByCSM + "\n"+ today.toISOString().substring(0, 10) +"\n"+this.template.querySelector('.validatedSeReassign').value; 
    fields['SE_Re_Engagement_Notes_by_CSM__c'] =  today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n"+this.seReengagementNoteValue + "\n"+this.seReEngagementtNotesByCSM; 
  }
  console.log('fields>>>>>',fields);
  const recordInput = { fields };
  updateRecord(recordInput)
  .then(() => {
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CADone,
              message: this.label.Re_EngageSucMsg,
              variant: 'success'
          })
      );
  })
  .catch(error => {
      console.error(' Error updating record ', error);
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CAErrorMsg,
              message: error.body.message,
              variant: 'error'
          })
      );
  })
  .finally(() => {
      this.isLoading = false;
      this.showReassignButton = false;
      this.showMarasCompleteButton = false;
      window.location.reload();
      
  });
  }
}
////SE Re-engagement  end

//delayed adoption  start
csmDelayedAdoptionNoteValidate() {
  const newValue = this.template.querySelector('lightning-input-rich-text').value;
  console.log('newValue>>>>>',newValue);
  this.csmDelayedAdoptionNoteValue = newValue;
  if (this.csmDelayedAdoptionNoteValue === undefined || this.csmDelayedAdoptionNoteValue === '') {
      this.csmDelayedAdoptionNoteValueValidity = true;
  }
  else {
      this.csmDelayedAdoptionNoteValueValidity = false;
  }
  console.log('newValue>2>>>>',this.csmDelayedAdoptionNoteValueValidity);
  return this.csmDelayedAdoptionNoteValueValidity;
}
handlecsmDelayedAdoptionClick(event){

  console.log('handlecsmDelayedAdoptionClick>>>>>');
  if(!this.csmDelayedAdoptionNoteValidate()){
    console.log('this.reAssignmentNoteValueValidity>>>>>',this.csmDelayedAdoptionNoteValueValidity);
  var today = new Date();
  event.preventDefault();
  this.isLoading = true;
  this.showDelayedAdoptionPopUP = false;
  const fields = {};
  fields['Id'] = this.cnaRecordId;  
  fields['Stage__c'] = this.label.CSM_SE_Delayed_Adoption;  
  if(this.csmDelayedAdoptionNotesByCSM === '' || this.csmDelayedAdoptionNotesByCSM === undefined){
    //fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10) +"\n" + this.template.querySelector('.validatedSeReassign').value;  
    fields['Delayed_Adoption_Notes_by_CSM__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n" + this.csmDelayedAdoptionNoteValue;  
  }else{
    //fields['Re_assignment_Note__c'] = this.seReassignmentNotesByCSM + "\n"+ today.toISOString().substring(0, 10) +"\n"+this.template.querySelector('.validatedSeReassign').value; 
    fields['Delayed_Adoption_Notes_by_CSM__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n"+this.csmDelayedAdoptionNoteValue +"\n" +this.csmDelayedAdoptionNotesByCSM; 
  }
  console.log('fields>>>>>',fields);
  const recordInput = { fields };
  updateRecord(recordInput)
  .then(() => {
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CADone,
              message: this.label.Delayed_SucMsg,
              variant: 'success'
          })
      );
  })
  .catch(error => {
      console.error(' Error updating record ', error);
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CAErrorMsg,
              message: error.body.message,
              variant: 'error'
          })
      );
  })
  .finally(() => {
      this.isLoading = false;
      this.showReassignButton = false;
      this.showMarasCompleteButton = false;
      window.location.reload();
      
  });
  }
}
////delayed  end

//failed stage note start
failedNoteValidate() {
  const newValue = this.template.querySelector('lightning-input-rich-text').value;
  this.seFailedNoteValue = newValue;
  if (this.seFailedNoteValue === undefined || this.seFailedNoteValue === '') {
      this.seFailedNoteValueValidity = true;
  }
  else {
      this.seFailedNoteValueValidity = false;
  }
  
  return this.seFailedNoteValueValidity;
}
handleFailedNoteClick(event){
  console.log('handleReassignClick1>>>>>');
  if(!this.failedNoteValidate()){
    console.log('this.reAssignmentNoteValueValidity>>>>>',this.seFailedNoteValueValidity);
  var today = new Date();
  event.preventDefault();
  this.isLoading = true;
  this.showNotesPopUpToMoveFailed = false;
  const fields = {};
  fields['Id'] = this.cnaRecordId;  
  fields['Stage__c'] = this.label.FailedStage;  
  if(this.seFailedstageNoteBySE === '' || this.seFailedstageNoteBySE === undefined){
    //fields['Re_assignment_Note__c'] = today.toISOString().substring(0, 10) +"\n" + this.template.querySelector('.validatedSeReassign').value;  
    fields['Notes__c'] = today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n" + this.seFailedNoteValue;  
  }else{
    //fields['Re_assignment_Note__c'] = this.seReassignmentNotesByCSM + "\n"+ today.toISOString().substring(0, 10) +"\n"+this.template.querySelector('.validatedSeReassign').value; 
    fields['Notes__c'] = + today.toISOString().substring(0, 10)+ "-" +this.userName  +"\n"+this.seFailedNoteValue +"\n"+this.seFailedstageNoteBySE; 
  }
  console.log('fields>>>>>',fields);
  const recordInput = { fields };
  updateRecord(recordInput)
  .then(() => {
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CADone,
              message: this.label.Failed_StageSucMsg,
              variant: 'success'
          })
      );
  })
  .catch(error => {
      console.error(' Error updating record ', error);
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CAErrorMsg,
              message: error.body.message,
              variant: 'error'
          })
      );
  })
  .finally(() => {
      this.isLoading = false;
      this.showReassignButton = false;
      this.showMarasCompleteButton = false;
      window.location.reload();
      
  });
  }
}
//failed stage note end
handleMarkasCompleteClick(event){
  console.log('handleMarkAsCompleteClick>>>>>');
  event.preventDefault();
  this.isLoading = true;
  const fields = {};
  fields['Id'] = this.cnaRecordId;  
  if(this.currentStage === this.label.SEAdoption){
    fields['Stage__c'] = this.label.CSMAdoption;
  }
  else if(this.currentStage === this.label.CSMAdoption){
    fields['Stage__c'] = this.label.Onboarded;
  }
     
  const recordInput = { fields };
  updateRecord(recordInput)
  .then(() => {
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.SuccessTitle,
              message: this.label.CAStageChangedMsg,
              variant: 'success'
          })
      );
       
      window.location.reload();
  })
  .catch(error => {
      console.error(' Error updating record ', error);
      this.dispatchEvent(
          new ShowToastEvent({
              title: this.label.CAErrorMsg,
              //message: error.body.message,
              message: error.body.output.errors[0].message,
              variant: 'error'
          })
      );
  })
  .finally(() => {
      this.isLoading = false;
  });
}
reengagementAttemptIncrement(event){
  console.log(' reengagementAttemptIncrement', this.reengagementAttemptCounter);
  this.reengagementAttemptCounter++;
  this.handleOnChange();
}
reengagementAttemptDecrement(event){
  console.log(' reengagementAttemptDecrement', this.reengagementAttemptCounter);
  this.reengagementAttemptCounter > 0 && this.reengagementAttemptCounter--;
  this.handleOnChange();
}

csmDelayedAttemptIncrement(event){
  console.log(' reengagementAttemptIncrement', this.csmDelayedAttemptCounter);
  this.csmDelayedAttemptCounter++;
  this.handleOnChange();
}
csmDelayedAttemptDecrement(event){
  console.log(' reengagementAttemptIncrement', this.csmDelayedAttemptCounter);
  this.csmDelayedAttemptCounter > 0 && this.csmDelayedAttemptCounter--;
  this.handleOnChange();
}

apexRefreshLoad(){
  console.log('refresh load');
  refreshApex(this.wiredCnaRecordsResult);
}

       
}