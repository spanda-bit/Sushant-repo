({
	removeFromList : function(component, index) {
        var recordId = component.get("v.recordId");
        var data = component.get("v.resources");
        data.splice(index, 1);
        console.log(data);
        var action = component.get("c.updateResources");
        action.setParams({
            "knowledgeRecordId" : recordId,
            "relatedResources" : data
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                component.set("v.resources",data);
            } else if(state === "ERROR"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Error!',
                    variant: 'error',
                    message: 'There has been an error connecting to the server.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Unknown Error',
                    variant: 'error',
                    message: 'There has been an unknown error.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
	},
    
    submitNewResource : function(component, title, url){
        var recordId = component.get("v.recordId");
        var data = component.get("v.resources");
        console.log(data);
        if(data != null){
            var newResource = {
                title: title,
                url: url
            }
            console.log(newResource);
            data.push(newResource);
        } else {
            data = [{
                title: title,
                url: url
            }];
        }
        console.log(data);
        var action = component.get("c.updateResources");
        action.setParams({
            "knowledgeRecordId" : recordId,
            "relatedResources" : data
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                component.set("v.resources",data);
            } else if(state === "ERROR"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Error!',
                    variant: 'error',
                    message: 'There has been an error connecting to the server.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Unknown Error',
                    variant: 'error',
                    message: 'There has been an unknown error.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    },
    
    validateDraft : function(component){
        var recordId = component.get("v.recordId");
        var action = component.get('c.isDraft');
        action.setParams({
            "knowledgeRecordId" : recordId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === 'SUCCESS'){
                var isDraft = response.getReturnValue();
                component.set("v.isDraft",isDraft);
            } else if(state === "ERROR"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Error!',
                    variant: 'error',
                    message: 'There has been an error connecting to the server.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            } else {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Unknown Error',
                    variant: 'error',
                    message: 'There has been an unknown error.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    }
})