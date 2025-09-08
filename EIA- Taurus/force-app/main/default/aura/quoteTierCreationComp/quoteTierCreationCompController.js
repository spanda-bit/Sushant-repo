({
     doInit: function(component, event, helper) {
         console.log('value in the Quote Id ' + component.get("v.QuoteId"));
     var action = component.get("c.getQuoteLineRecords");
        action.setParams({
            "quoteId": component.get("v.QuoteId")
        });
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                console.log(result.getReturnValue());
                component.set("v.QuoteLineList",result.getReturnValue());   
            }
        });
        $A.enqueueAction(action);
    },
    // function for create new object Row in Quote Tier List 
    addNewRow: function(component, event, helper) {
        var quoteLineId = event.getParam("QuoteLineId");
        helper.createObjectData(component, event,quoteLineId);
    },
 
    // function for delete the row 
    removeDeletedRow: function(component, event, helper) {
        // get the selected row Index for delete, from Lightning Event Attribute  
        var index = event.getParam("indexVar");
        // get the all List (quoteTierList attribute) and remove the Object Element Using splice method    
        var AllRowsList = component.get("v.quoteTierList");
        AllRowsList.splice(index, 1);
        // set the quoteTierList after remove selected row element  
        component.set("v.quoteTierList", AllRowsList);
    },
    // function for save the Records 
    Save: function(component, event, helper) {
        let button = event.getSource();
        button.set('v.disabled',true);
        // first call the helper function in if block which will return true or false.
        // this helper function check the "first Name" will not be blank on each row.
        if (helper.validateRequired(component, event)) {
            // call the apex class method for save the Contact List
            // with pass the contact List attribute to method param.  
            var action = component.get("c.saveQuoteTier");
            action.setParams({
                "ListQuoteTier": component.get("v.quoteTierList")
            });
            // set call back 
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    // if response if success then reset/blank the 'contactList' Attribute 
                    // and call the common helper method for create a default Object Data to Contact List 
                    component.set("v.quoteTierList", []);
                    component.set("v.ShowChildComp",false);
                    helper.createObjectData(component, event);
                    alert('record Save');
                }
            });
            // enqueue the server side action  
            $A.enqueueAction(action);
        }
    },
    ShowChild:function(component,event,helper){
        //component.set("v.QuoteLineId",event.target.id);
        var quoteLineId = event.target.id;
        var action = component.get("c.getProductName");
        action.setParams({
            "quoteLineId":event.target.id 
        });
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === "SUCCESS") {
               
                component.set("v.ProductName",result.getReturnValue());  
                component.set("v.QuoteLineId",event.target.id);
                helper.createObjectData(component, event,quoteLineId);
                component.set("v.ShowChildComp",true);
            }
        });
        $A.enqueueAction(action);
        
    },
     closeModel:function(component, event, helper){
        component.set("v.ShowChildComp",false);
         component.set("v.quoteTierList", [])
    },
    cancel : function(component,event,helper){
        var quoteIdFromVf=component.get("v.QuoteId");
        var url=  $A.get("$Label.c.ProdBackBackButton")+quoteIdFromVf+'#/quote/le?qId='+quoteIdFromVf;
        window.location.replace(url);
        
    }
})