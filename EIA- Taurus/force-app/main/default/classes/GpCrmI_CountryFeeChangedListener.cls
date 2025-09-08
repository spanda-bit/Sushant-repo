public class GpCrmI_CountryFeeChangedListener {
    
    //Country_Specific_Fee__c update or create
    @InvocableMethod(label='GpCrmI_CountryFeeChangedListener'
                     description='GpCrmI_CountryFeeChangedListener'
                     category='Country Specific Fee')
    public static void send(List<Id> feeIds) {
        GpCrmI_CountryFeeChangedBatchable.run(feeIds);
    }
}