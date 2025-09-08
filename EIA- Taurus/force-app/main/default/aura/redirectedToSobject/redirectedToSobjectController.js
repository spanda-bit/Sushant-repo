({
    init : function(component, event, helper) {
        var recordToRedirected = component.get("v.recId");
        var buttonName = event.getSource().get("v.name");
		var action ="";
   
        if (buttonName.includes('ButtonNext1') ){
            if (component.get("v.onFinalPage") == true){
            	action="FINISH";
            } else{
                action="NEXT";
            }              
        } else{
            action="BACK";    
        }
        component.set("v.buttonClick", buttonName);
        console.log("action is: "+ action);
        console.log("action is: recordToRedirected "+ recordToRedirected);
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": recordToRedirected,
            "slideDevName": "detail"
        });
        navEvt.fire();
        var navigate = component.get('v.navigateFlow');  
        navigate(action);
       
    }
})