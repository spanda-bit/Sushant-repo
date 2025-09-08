trigger TurtlKnowledgeTrigger on Knowledge__kav (before insert, before update) {
    // Query for the RecordType for Turtl
    Id turtlRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Knowledge__kav' AND DeveloperName = 'Turtl'].Id;
    

    if(Trigger.isInsert){
        for (Knowledge__kav record : Trigger.new){
            if (record.RecordTypeId == turtlRecordTypeId){
                record = TurtlKnowledgeTriggerHandler.modifyFieldsBeforeInsertion(record);
            }
        }
    }
    else if(Trigger.isUpdate){

        Knowledge__kav oldRecord;
        
        for (Knowledge__kav record : Trigger.new){
            if (record.RecordTypeId == turtlRecordTypeId){
                
                oldRecord = Trigger.oldMap.get(record.Id);
                record = TurtlKnowledgeTriggerHandler.modifyFieldsBeforeUpdate(record, oldRecord);
            }
        }
    }
}