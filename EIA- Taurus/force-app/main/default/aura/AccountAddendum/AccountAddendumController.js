({
	init: function (component, event, helper) {
        component.set('v.columns', [
            {label: 'PriceBook Name', fieldName: 'Name', type: 'text'},
            {label: 'Active', fieldName: 'IsActive', type: 'checkbox'},
            /*{
                label: 'Close date',
                fieldName: 'closeDate',
                type: 'date',
                typeAttributes: {
                    weekday: 'short',
                    year: 'numeric',
                    month: 'short',
                    day: 'numeric',
                    hour: '2-digit',
                    minute: '2-digit'
                }
            },
            {label: 'Subscription Type', fieldName: 'SBQQ__SubscriptionType__c', type: 'text'}*/
            /*{label: 'Amount', fieldName: 'amount', type: 'currency', typeAttributes: { currencyCode: 'EUR'}},
            {label: 'Contact Email', fieldName: 'contact', type: 'email'},
            {label: 'Contact Phone', fieldName: 'phone', type: 'phone'},
            {label: 'Website', fieldName: 'website', type: 'url', typeAttributes: { target: '_parent'}},
            {label: 'Address', fieldName: 'address', type: 'location'}*/
        ]);
        component.set('v.isStep1',true);
        var action = component.get('c.getActivePriceBooks');
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") { 
                console.info('Got Products');
                component.set('v.data',response.getReturnValue());
            }else {
                console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                alert(JSON.stringify(response.getError()));
            }
        });
        $A.enqueueAction(action);

    },
    
    updateSelectedText: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        component.set('v.selectedPriceBook', selectedRows[0].Id);
        component.set('v.selectedPriceBookName', selectedRows[0].Name);
    },
            
    /*selectPriceBook : function(component,event,helper){
        var selectedPricebook = component.get('v.selectedPriceBook');
        if(selectedPricebook != null){
        	component.set("v.isStep1",false);
        	component.set("v.isStep2",true);
        }else{
            var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message: 'Please select a Pricebook first !',
                    duration:' 5000',
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
        }
    },*/

    onPricingChange : function(component,event,helper){
        var selectedPricebook = component.get('v.selectedPriceBook');
        if(selectedPricebook != null){
        	component.set("v.isStep1",false);
        	component.set("v.isStep2",true);
        }else{
            var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message: 'Please select a Pricebook first !',
                    duration:' 5000',
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
        }
        
       		
            var action = component.get('c.getActiveProducts');
            action.setParams({
                pricebookId : component.get("v.selectedPriceBook"),
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                        component.set('v.ProductColumns', [
                        {label: 'Product Name', fieldName: 'Name', type: 'text'},
                        {label: 'Product Code', fieldName: 'ProductCode', type: 'text'},
                        ]);
                        component.set('v.ProductData',response.getReturnValue());
                        component.set('v.maxRowSelectionProducts',response.getReturnValue().length); 
                        if(response.getReturnValue() === null){
                        	var message = "No Product Records for " +component.get('v.selectedPriceBookName') +" Pricebook.";
							component.set('v.message',message);
                        }
                }else {
                    console.error(logPrefix + " Error: " + JSON.stringify(response.getError())); 
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message: response.getError(),
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });        
                }
            });
            $A.enqueueAction(action);
        
    },
                        
	updateSelectedTextProducts : function (component, event) {
        var selectedRows = event.getParam('selectedRows');
		console.log('$$'+JSON.stringify(selectedRows));              
        component.set('v.selectedProductIds', selectedRows);
	},
    
    Previous : function (component,event){
        component.set("v.isStep1",true);
        component.set("v.isStep2",false);
    },

	Save : function (component, event) {
        var selectedProducts = component.get('v.selectedProductIds');
        
        if(selectedProducts.length > 0){
            var action = component.get('c.savePPSRecords');
            action.setParams({
                products : component.get("v.selectedProductIds"),
                pricebook : component.get("v.selectedPriceBook"),
                acctId : component.get("v.recordId") 
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: 'Product Specification Records were created Successfully !',
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                    $A.get("e.force:closeQuickAction").fire();
                }else {
                    console.error(logPrefix + " Error: " + JSON.stringify(response.getError()));
                    alert(JSON.stringify(response.getError()));
                }
            });
            $A.enqueueAction(action);
        }else{
            		var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message: 'Please select atleast 1 Product.',
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
        }
    }
     
})