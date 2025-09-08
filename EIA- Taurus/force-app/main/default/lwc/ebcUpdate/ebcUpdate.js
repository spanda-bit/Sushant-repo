import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { NavigationMixin } from "lightning/navigation";
import cloneEBC from "@salesforce/apex/EBC_CloneHelper.cloneEBCLWC";
//import getDialogueFields from "@salesforce/apex/EBC_CloneHelper.getDialogueFieldNames"; 

export default class EbcUpdate extends NavigationMixin(LightningElement) {
	@api recordId; // Automatically populated with the record ID
	@track isLoading = false;
	@track clone = null;
	@track errorMessage;
	@track dialogueFields = [];
	@track isOpenModal = false;
	
	// this is called when the "update" button is pressed
	@api invoke() {
		this.isLoading = true;
		//this.getFieldList();
		this.handleUpdateButton();
	}

	// this gets the names of all fields defined in the "Update_Dialogue_Fields" field set
	// getFieldList(){
	// 	getDialogueFields()
	// 	.then(result =>{
	// 		this.dialogueFields = result;
	// 	})
	// 	.catch(error => {
	// 		this.handleError(error);
	// 	});
	// }
	
	handleUpdateButton(){
		// apex method that queries all EBC fields via metadata,creates and returns a clone
		cloneEBC({ebcId: this.recordId})
		// if the cloning was successful, stop the loading spinner, show a success pop up and navigate to the cloned record
		.then(result => {
			this.clone = result;
			this.isLoading = false;
			this.showNotification('Success', 'Employer Burden Component cloned successfully. Please note that this record needs to have an effective date and be approved before it becomes active for calculations.', 'success');
			this.navigateToRecordPage('view');
			//this.isOpenModal = true;
		})
		// if there was an error, stop the loading spinner, show an error pop up and quit the quick action (remain on the same page)
		.catch(error => {
			this.handleError(error);
		});
	}
	
	// record-edit-form methods
	handleSubmit(event){
		this.isLoading = true;
		this.isOpenModal = false;
	}

	handleSuccess(event){
		//const updatedRecord = event.detail.id;
		this.isLoading = false;
		this.showNotification('Success', 'Employer Burden Component updated successfully.', 'success');
		this.navigateToRecordPage('view');
	}
	
	// error handling
	handleError(error){
		this.isLoading = false;
		this.isOpenModal = false;
		this.errorMessage = error.body.message;
		this.showNotification('Error', this.errorMessage, 'error');
		this.closeQuickAction(); 
	}
	
	// helpers and navigation
	showNotification(title, message, variant) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant,
		});
		this.dispatchEvent(event);
	}
	
	closeQuickAction() {
		this.dispatchEvent(new CloseActionScreenEvent());
	}
	
	// possible modes: 'view', 'edit'
	navigateToRecordPage(mode) {
		this[NavigationMixin.Navigate]({
			type: "standard__recordPage",
			attributes: {
				recordId: this.clone.Id,
				objectApiName: "Employer_Burden_Component__c", 
				actionName: mode,
			},
		});
	}
}