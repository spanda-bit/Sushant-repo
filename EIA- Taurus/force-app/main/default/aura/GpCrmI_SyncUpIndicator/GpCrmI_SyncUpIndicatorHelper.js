({
    loadData : function(component, event, helper, callback) {
        const recordId = component.get("v.recordId");
        const logPrefix = "[SFDC2GP] ";
        
        
        
        if (recordId.startsWith("001")) {
            helper.loadAccountStatus(component, event,helper, callback);
        } else if (recordId.startsWith("006")) {
            helper.loadOpportunityStatus(component, event, helper, callback);            
        }else{
            throw new Error(`Unsupported object for the record ${recordId} 
                            Only Account and Opportunity objects are supported`);
        }
    },
    
    handleChangeEvent : function(component, event, helper) {
        const logPrefix = "[SFDC2GP] ";
        var changeType = event.getParams().changeType;
        console.info(logPrefix + "event change type " + changeType); 
        if(changeType === 'CHANGED' && event.getParams().changedFields){  
            const changedFields = event.getParams().changedFields;
            if(event.getParams().changedFields.IsWon){
                const wasClosedAsWon = changedFields.IsWon.oldValue == false && changedFields.IsWon.value === true;
                console.info(logPrefix + "wasClosedAsWon "+wasClosedAsWon);  
                component.set("v.syncInProgress", wasClosedAsWon);
            }
            
        }
        
    },
    
    loadAccountStatus : function(component, event, helper, callback) {
        
        const logPrefix = "[SFDC2GP] ";
        const recordId = component.get("v.recordId");
        console.info(logPrefix + "getting status for account " + recordId);
        
        const action1 = component.get("c.hasAtLeastClosedWonOpportunity");
        action1.setParams({
            recordId: recordId
        });
        
        action1.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const hasOppty = response.getReturnValue();
                console.info(logPrefix + "hasOppty " + hasOppty);
                
                /////////
                const action = component.get("c.getSyncUpStatusAccount");
                action.setParams({
                    recordId: recordId
                });
                action.setCallback(this, function(response) {
                    const state = response.getState();
                    console.info(logPrefix + "state " + state);
                    if (state === "SUCCESS") {
                        const account = response.getReturnValue();
                        console.info(logPrefix + "account " + JSON.stringify(account));
                        // only display the component on the Account record page if it has at leas one closed one oppty
                        // and client id was sync from GPP
                        // const showComponent = hasOppty && account.GPP_Client_Id__c != undefined;
                        const showComponent = true;
                        component.set("v.showComponent", showComponent);
                        
                        const gppSent = account.GPP_Last_Sent_Date__c !== undefined;
                        component.set("v.gppSent", gppSent);
                        
                        const gppSynced = account.GPP_Last_Sync_Up_Date__c !== undefined;
                        component.set("v.gppSynced", gppSynced);
                        
                        const gppClientLinked = account.GPP_Client_Id__c !== undefined;
                        component.set("v.gppClientLinked", gppClientLinked);
                        
                        component.set("v.gppClientId", account.GPP_Client_Id__c);
                        
                        component.set(
                            "v.gppSentDate",
                            $A.localizationService.formatDate(
                                account.GPP_Last_Sent_Date__c,
                                "MM/dd/yyyy, hh:mm:ss a"
                            )
                        );
                        
                        component.set(
                            "v.gppSyncedDate",
                            $A.localizationService.formatDate(
                                account.GPP_Last_Sync_Up_Date__c,
                                "MM/dd/yyyy, hh:mm:ss a"
                            )
                        );  
                        
                        const gppPricingSyncedDate = account.GPP_Last_Pricing_Sync_Up_Date__c;
                        const gppPricingSycned = gppPricingSyncedDate !== undefined;
                        
                        if(gppPricingSycned){
                            const gppPricingSyncedErrorMessage = account.GPP_Last_Pricing_Sync_Up_Error_Message__c;
                            const showPricingSyncUpWarningMessage = gppPricingSyncedErrorMessage || false
                            component.set("v.showPricingSyncedData", gppPricingSycned);
                            component.set("v.showPricingSyncUpWarningMessage", showPricingSyncUpWarningMessage);
                            component.set("v.gppPricingSyncUpErrorMessage", gppPricingSyncedErrorMessage);
                            component.set("v.gppPricingSyncedDate", $A.localizationService.formatDate(
                                gppPricingSyncedDate,
                                "MM/dd/yyyy, hh:mm:ss a"
                            ));
                            
                        }
                        
                        
                        const showWarningMessage = account.GPP_Last_Sync_Up_Error_Message__c || false
                        const showSyncedUpWarningMessage = account.GPP_Last_Sync_Up_Error_Message__c || false
                        component.set("v.showSyncUpWarningMessage", showWarningMessage);
                        component.set("v.showSyncedUpWarningMessage", showSyncedUpWarningMessage);
                        component.set("v.gppSyncUpErrorMessage", account.GPP_Sync_Up_Summary_Error_Message__c);
                        component.set("v.gppSyncedUpErrorMessage", account.GPP_Sync_Up_Summary_Error_Message__c);
                        component.set("v.gppSyncUpErrorMessageExtended", account.GPP_Last_Sync_Up_Error_Message__c);
                        
                        if(account.GPP_Mig_Renegotiation_Comp_Date__c  != undefined){
                            component.set("v.showMigRenegotiationCompDate", true);
                            component.set(
                                "v.gppMigRenegotiationCompDate",
                                $A.localizationService.formatDate(
                                    account.GPP_Mig_Renegotiation_Comp_Date__c,
                                    "MM/dd/yyyy, hh:mm:ss a"
                                )
                            ); 
                        } else {
                            component.set("v.showMigRenegotiationCompDate", false);
                        }
                        
                        if(callback) callback('done', null);
                        
                    }else {
                        console.error(logPrefix + "Error: " + JSON.stringify(response.getError()));
                        if(callback) callback(null, response.getError());
                    }
                });
                $A.enqueueAction(action);
                /////////
            }else {
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError()));
            }
        });
        
        $A.enqueueAction(action1);
    },
    
    
    loadOpportunityStatus : function(component, event, helper, callback) {
        const logPrefix = "[SFDC2GP] ";
        const recordId = component.get("v.recordId");
        console.info(logPrefix + "getting status for opportunity " + recordId);
        
        const action = component.get("c.getSyncUpStatusOpportunity");
        action.setParams({
            recordId: recordId
        });
        
        action.setCallback(this, function(response) {
            const state = response.getState();
            console.info(logPrefix + "state " + state);
            if (state === "SUCCESS") {
                const opportunity = response.getReturnValue();
                console.info(logPrefix + "opportunity " + JSON.stringify(opportunity));
                let isSyncableRecord = false;
                if(opportunity.RecordType){
                    isSyncableRecord = opportunity.RecordType.DeveloperName === 'Main_Record_Type' || opportunity.RecordType.DeveloperName === 'Self_Serve';
                    component.set("v.isSyncableRecord", isSyncableRecord);
                }
                
                component.set("v.showComponent", true);
                if(isSyncableRecord){
                    
                    console.info(logPrefix + "oppty account " + JSON.stringify(opportunity.Account));
                    const gppSent = opportunity.GPP_Last_Sent_Date__c !== undefined;
                    
                    const gppPricingSyncedDate = opportunity.Account ? opportunity.Account.GPP_Last_Pricing_Sync_Up_Date__c : undefined;
                    const gppPricingSycned = gppPricingSyncedDate !== undefined;
                    
                    const gppSynced = opportunity.GPP_Last_Sync_Up_Date__c !== undefined;
                    const showPricingSyncedData = gppPricingSycned && opportunity.IsWon === true && gppSent && gppSynced;
                    component.set("v.showPricingSyncedData", showPricingSyncedData);
                    
                    if(gppPricingSycned){
                        const gppPricingSyncedErrorMessage = opportunity.Account ? opportunity.Account.GPP_Last_Pricing_Sync_Up_Error_Message__c : undefined;
                        const showPricingSyncUpWarningMessage = gppPricingSyncedErrorMessage || false
                        
                        component.set("v.showPricingSyncUpWarningMessage", showPricingSyncUpWarningMessage);
                        component.set("v.gppPricingSyncUpErrorMessage", gppPricingSyncedErrorMessage);
                        component.set("v.gppPricingSyncedDate", $A.localizationService.formatDate(
                            gppPricingSyncedDate,
                            "MM/dd/yyyy, hh:mm:ss a"
                        ));
                        
                    }
                    
                    const gppDocumentsSynced = opportunity.GPP_Last_Documents_Sync_Up_Date__c !== undefined;
                    const showDocumentsSyncedData = gppDocumentsSynced && opportunity.IsWon === true && gppSent && gppSynced;
                    component.set("v.showDocumentsSyncedData", showDocumentsSyncedData);
                    
                    if(gppDocumentsSynced){
                        console.info(opportunity.GPP_Documents_Sync_Up_Error_Message__c);
                        const showDocumentsSyncUpWarningMessage = opportunity.GPP_Documents_Sync_Up_Error_Message__c || false;
                        component.set("v.showDocumentsSyncUpWarningMessage", showDocumentsSyncUpWarningMessage);
                        component.set("v.gppDocumentsSyncUpErrorMessage", opportunity.GPP_Documents_Sync_Up_Error_Message__c);
                        component.set("v.gppDocumentsSyncedDate", $A.localizationService.formatDate(
                            opportunity.GPP_Last_Documents_Sync_Up_Date__c, "MM/dd/yyyy, hh:mm:ss a"));
                        
                    }
                    
                    component.set("v.gppSent", gppSent);
                    component.set("v.gppSynced", gppSynced);
                    
                    const gppClientLinked = opportunity.Account.GPP_Client_Id__c !== undefined;
                    component.set("v.gppClientLinked", gppClientLinked);
                    
                    let sentDate;
                    if(!opportunity.GPP_Last_Sent_Date__c && opportunity.Account.GPP_Last_Sent_Date__c){
                        sentDate = opportunity.Account.GPP_Last_Sent_Date__c;
                    }else{
                        sentDate = opportunity.GPP_Last_Sent_Date__c;
                    }
                    component.set(
                        "v.gppSentDate",
                        $A.localizationService.formatDate(
                            sentDate,
                            "MM/dd/yyyy, hh:mm:ss a"
                        )
                    );
                    
                    let syncedDate;
                    if(!opportunity.GPP_Last_Sync_Up_Date__c && opportunity.Account.GPP_Last_Sync_Up_Date__c && opportunity.Account.GPP_Client_Id__c){
                        syncedDate = opportunity.Account.GPP_Last_Sync_Up_Date__c;
                    }else{
                        syncedDate = opportunity.GPP_Last_Sync_Up_Date__c;
                    }
                    component.set(
                        "v.gppSyncedDate",
                        $A.localizationService.formatDate(
                            syncedDate,
                            "MM/dd/yyyy, hh:mm:ss a"
                        )
                    );
                    const showWarningMessage = opportunity.GP_Sync_Up_Error_Message__c || false
                    const showSyncedUpWarningMessage = opportunity.GP_Sync_Up_Error_Message__c || false
                    component.set("v.showSyncUpWarningMessage", showWarningMessage);
                    component.set("v.showSyncedUpWarningMessage", showSyncedUpWarningMessage);
                    component.set("v.gppSyncUpErrorMessage", opportunity.GPP_Sync_Up_Summary_Error_Message__c);
                    component.set("v.gppSyncedUpErrorMessage", opportunity.GPP_Sync_Up_Summary_Error_Message__c);
                    component.set("v.gppSyncUpErrorMessageExtended", opportunity.GP_Sync_Up_Error_Message__c);
                    
                    component.set("v.showComponent", opportunity.StageName === "Contract" || opportunity.StageName === "Closed Won" );
                    component.set("v.showNewBusinessNotClosed", opportunity.StageName === "Contract");
                    component.set("v.gppClientId", opportunity.Account.GPP_Client_Id__c);
                    
                    const showInProgress = opportunity.StageName === "Closed Won" && !showWarningMessage && !sentDate;
                    component.set("v.syncInProgress", showInProgress);
                    
                    helper.handleChangeEvent(component, event, helper);
                    
                }
                
                if(callback) callback('done', null);
                
                
                
            } else{
                console.error(logPrefix + "Error: " + JSON.stringify(response.getError()));
                
                if(callback) callback(null, response.getError());
            }
            
        });
        $A.enqueueAction(action);
    },
    
})