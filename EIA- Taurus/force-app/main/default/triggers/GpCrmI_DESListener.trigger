// DES stands for Digitally Enabled Sales
trigger GpCrmI_DESListener on GpCrmI_DES__e (after insert) {
    GpCrmI_DESLeadHelper.processDESPlatformEvent(Trigger.New);
    if(System.Label.DES_Feature_Flag == 'True'){
        GpCrmI_LeadHelper.processDESPlatformEvent(Trigger.New);
    }
    
}