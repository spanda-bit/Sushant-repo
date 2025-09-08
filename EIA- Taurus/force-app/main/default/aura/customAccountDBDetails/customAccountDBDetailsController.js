({
    init : function(cmp, event, helper) {
        var accId = cmp.get("v.recordId");
        var action = cmp.get("c.getDBRecordId");
        action.setParams({
            "accId" : accId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === 'SUCCESS'){
                cmp.set("v.dbRecId",response.getReturnValue());
            } else if(state === 'ERROR'){
                
            } else {
                
            }
        });
        $A.enqueueAction(action);
	}
})