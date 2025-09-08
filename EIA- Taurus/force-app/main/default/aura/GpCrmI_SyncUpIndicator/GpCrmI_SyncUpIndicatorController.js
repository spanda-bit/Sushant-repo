({
    
    doInit: function(component, event, helper) {
        const recordId = component.get("v.recordId");
        const isAccountRecord = recordId.startsWith("001");
        const isOpportunityRecord = recordId.startsWith("006");
        component.set('v.isAccountRecord', isAccountRecord);
        component.set('v.isOpportunityRecord', isOpportunityRecord);
        
        if(!isAccountRecord && !isOpportunityRecord){
            throw new Error(`Unsupported object for the record ${recordId} Only Account and Opportunity objects are supported`);
        }
        
        const host = window.location.host; // example: globalizationpartners--starforce.sandbox.lightning.force.com
        let baseUrl = 'https://goglobal.globalization-partners.com';
        if(host.includes('--gpint.sandbox')){
            baseUrl = 'https://work-uat.dev.gpdev.us';
        }else if(host.includes('--gpuat.sandbox')){
            baseUrl = 'https://uat.release.globalization-partners.us';
        } else if(host.includes('.sandbox')){
            baseUrl = 'https://no-mapped-env.gpdev.us';
        } 
        component.set("v.gppBaseUrl", baseUrl);
        
        helper.loadData(component, event, helper);
        
    },
    
    toggleExtendedErrorMessage: function(component, event, helper) {
        const message = component.find('extendedErrorMessage');
        $A.util.toggleClass(message, "slds-hide");
        
        const icon = component.find('seeMoreIcon');
        $A.util.toggleClass(icon, "slds-hide");
        
    },
    
    refresh: function(component, event, helper) {
        event.getSource().set("v.label","Loading...");
        helper.loadData(component, event, helper, function(result, error){
            event.getSource().set("v.label","Refresh");
            if(error) alert(error);
        });
    },
    
    reSync: function(component, event, helper){
        const recordId = component.get("v.recordId");
        const logPrefix = "[SFDC2GP] re-sync";
        console.info(logPrefix + " re-syncing...");
        
        event.getSource().set("v.label","Loading...");
        
        const isAccount = recordId.startsWith("001");
        
        const action = isAccount ? component.get("c.reSyncAccount") : component.get("c.reSyncOpportunity");
        action.setParams({
            recordId: recordId
        });
        action.setCallback(this, function(response) {
            const state = response.getState();
            const toastEvent = $A.get("e.force:showToast"); // to show a toast message
            if (state === "SUCCESS") {
                console.info(logPrefix + " SUCCESS RE-SYNC...");
                toastEvent.setParams({
                    "title": "Done",
                    "type": "success",
                    "message": "Record sent to GPP to be re-synced"
                });
                toastEvent.fire();
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                alert(JSON.stringify(response.getError()));
            }
            
            event.getSource().set("v.label","Re-sync");
        });
        $A.enqueueAction(action);
    },	
    
    openDataPreviewModal : function(component, event, helper) {
        component.set('v.showDataPreviewModal', true);
    },
    
    closeDataPreviewModal : function(component, event, helper) {
        component.set('v.showDataPreviewModal', false);
    },
    
});