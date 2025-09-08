public virtual class ResellerConfigWrapper {
    public virtual Integer getMonthsUntilArchived(){
       Decimal decVal= Reseller_Partner_Configuration__mdt.getInstance('Default_Configuration').Months_until_Quote_Summaries_archived__c;
        return (decVal !=null)?decVal.intValue():0;
    }
    public virtual Integer getMonthsUntilDeleted(){
        Decimal decVal= Reseller_Partner_Configuration__mdt.getInstance('Default_Configuration').Months_until_Quote_Summaries_deleted__c;
    return (decVal !=null)?decVal.intValue():0;
    }
    public virtual Integer getMonthsUntilPartnerQuotesDeleted(){
        Decimal decVal= Reseller_Partner_Configuration__mdt.getInstance('Default_Configuration').Months_until_Partner_Quotes_deleted__c;
        return (decVal !=null)? decVal.intValue():0;
    }
}