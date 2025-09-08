({
    doInit : function(cmp, event, helper) {
        var workspaceAPI = cmp.find("workspace");
        workspaceAPI.isConsoleNavigation().then(function(response) {
            console.log(response);
            cmp.set("v.consoleNav",response);
        })
        .catch(function(error) {
            console.log(error);
        });
    },
    
    publishNewArticleStandardPage : function(cmp, evt, helper){
        var recId = cmp.get("v.recordId");
        var action = cmp.get("c.customKnowledgePublishAction");
        action.setParams({
            "kId": recId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "success",
                    "title": "Success!",
                    "message": "The record has been updated successfully.",
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
                
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recId
                });
                navEvt.fire();
            } else if(state === "ERROR"){
                var errors = response.getError();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "error",
                    "title": "Error!",
                    "message": errors[0].message,
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "warning",
                    "title": "Warning!",
                    "message": "Unknown error",
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    },
    
    publishNewArticleConsoleNav : function(cmp, evt, helper){
        var recId = cmp.get("v.recordId");
        var action = cmp.get("c.customKnowledgePublishAction");
        action.setParams({
            "kId": recId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "success",
                    "title": "Success!",
                    "message": "The record has been updated successfully.",
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
                
                var workspaceAPI = cmp.find("workspace");
                workspaceAPI.getFocusedTabInfo().then(function(response) {
                    var focusedTabId = response.tabId;
                    workspaceAPI.refreshTab({
                        tabId: focusedTabId,
                        includeAllSubtabs: true
                    });
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                })
                .catch(function(error) {
                    console.log(error);
                });
            } else if(state === "ERROR"){
                var errors = response.getError();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "error",
                    "title": "Error!",
                    "message": errors[0].message,
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "warning",
                    "title": "Warning!",
                    "message": "Unknown error",
                    "mode": "pester",
                    "duration": 3000
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    }
})