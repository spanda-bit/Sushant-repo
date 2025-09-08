trigger CNAAdoptionAuditTrg on Customer_Adoption__c (after insert,after update,after delete) {
	if (Trigger.isInsert || Trigger.isUpdate) {
        CommonAuditFieldController.createAuditTrail(Trigger.new,Trigger.OldMap, 'Customer_Adoption__c');
    }
    if (Trigger.isDelete) { 
        CommonAuditFieldController.createAuditTrail(Trigger.OldMap, 'Customer_Adoption__c');
    }
}