({
	doInit : function(component, event, helper) {
		//Retrieve links from the custom field Lessonly_Resources__c
		var recordId = component.get("v.recordId");
		var action = component.get('c.retrieveResources');
        action.setParams({
            "knowledgeRecordId" : recordId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var data = response.getReturnValue();
                helper.validateDraft(component);
                component.set("v.resources", data);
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
    
    addRecord : function(component, event, helper){
        console.log('Add');
        component.set("v.flag",false);
    },
    
    cancelChange : function(component, event, helper){
        console.log('Cancel');
        component.set("v.flag",true);
        component.set("v.inputTitle","");
        component.set("v.inputURL","");
    },
    
    saveRecord : function(component, event, helper){
        var title = component.get("v.inputTitle");
        var url = component.get("v.inputURL");
        console.log('Save');
        if(title.length && url.length){
            component.set("v.flag",true);
            component.set("v.inputTitle","");
            component.set("v.inputURL","");
            helper.submitNewResource(component, title, url);
        } else {
            console.log('Missing details');
            var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Error!',
                    variant: 'error',
                    message: 'The Title and URL most be not null values.',
                    mode:'pester',
                    duration:3000
                });
                toastEvent.fire();
        }
    },
    
    editRecord : function(component, event, helper){
        var target = event.target;
        var rowIndex = target.getAttribute("data-row-index");
        console.log('Edit index:'+rowIndex);
    },
    
    deleteRecord : function(component, event, helper){
        var target = event.target;
        var rowIndex = target.getAttribute("data-row-index");
        console.log('Delete index:'+rowIndex);
        helper.removeFromList(component, rowIndex);
    }
})