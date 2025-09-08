public with sharing class UpdatePriceOnVCMAndPBEOnCSFUpdate {
    @InvocableMethod(label='Update VCM and PBE')
    public static void updateVCMAndPBEOnCSFChange(List<Country_Specific_Fee__c> listOfCSF){
        database.executeBatch(new UpdatePriceOnVCMAndPBEOnCSFUpdateBatch(listOfCSF),100);
    }
}