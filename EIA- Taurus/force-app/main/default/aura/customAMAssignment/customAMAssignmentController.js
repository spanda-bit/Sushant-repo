({
    init : function(cmp, event, helper){
        var accId = cmp.get("v.recordId");
        var action = cmp.get("c.getType");
        action.setParams({
            "accId" : accId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                cmp.set("v.flag",response.getReturnValue());
            } else if(state === "ERROR"){
                
            } else {
                
            }
        });
        $A.enqueueAction(action);
    },
    
    runDE : function(cmp, event, helper) {
        var recId = cmp.get("v.recordId");
        var action = cmp.get("c.updateAcc");
        action.setParams({
            "accId" : recId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": "success",
                    "title": "Success!",
                    "message": "The new AM has been requested successfully.",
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
    }
})