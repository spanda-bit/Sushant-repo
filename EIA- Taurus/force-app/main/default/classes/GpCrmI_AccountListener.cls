public without sharing class GpCrmI_AccountListener {
    
    @InvocableMethod(label='GpCrmI_AccountListener' 
                     description='GpCrmI_AccountListener'
                     category='Account')
    public static void syncUp(List<Id> ids){
        GpCrmI_AccountBatchable.run(ids);

    }
    
    // How to run: 
    // List<Id> accounts = new List<Id>();
    // accounts.add('00152000014ddupAAA');
    // accounts.add('00152000014dduHAAQ');
    // GpCrmI_AccountListener.syncUp(accounts);
}