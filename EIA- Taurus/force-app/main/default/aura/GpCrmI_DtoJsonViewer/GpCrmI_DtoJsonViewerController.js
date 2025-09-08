({
    recordUpdated : function(component, event, helper) {
        const payload = component.get('v.dtoRecord.Payload__c');
        let _json = JSON.parse(payload);
        _json = JSON.stringify(_json, null, 2);
        component.set('v.payload', _json);
    }
})