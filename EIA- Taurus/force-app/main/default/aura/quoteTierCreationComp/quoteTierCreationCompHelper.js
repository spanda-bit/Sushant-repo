({
    createObjectData: function(component, event,quoteLineId) {
        // get the contactList from component and add(push) New Object to List  
        var RowItemList = component.get("v.quoteTierList");
        RowItemList.push({
            'sobjectType': 'Quote_Line_Tiers__c',
            'Name':'',
            'Lower_Bound__c': '',
            'Upper_Bound__c': '',
            'Monthly_Service_Fee__c': '',
            'Min_Monthly_Service_Fee__c': '',
            'Monthly_Fee__c':'',
            'Quote_Line__c':quoteLineId
           
            
        });
        // set the updated list to attribute (contactList) again    
        component.set("v.quoteTierList", RowItemList);
    },
    // helper function for check if first Name is not null/blank on save  
    validateRequired: function(component, event) {
        var isValid = true;
        var allContactRows = component.get("v.quoteTierList");
        for (var indexVar = 0; indexVar < allContactRows.length; indexVar++) {
            if (allContactRows[indexVar].Lower_Bound__c == '') {
                isValid = false;
                alert('Lower Bound Can\'t be Blank on Row Number ' + (indexVar + 1));
            }
        }
        return isValid;
    },
})