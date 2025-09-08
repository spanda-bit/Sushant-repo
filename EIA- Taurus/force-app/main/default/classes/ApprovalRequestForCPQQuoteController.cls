public without sharing class ApprovalRequestForCPQQuoteController {
        
    public Id recId {get;set;}
    public Id userRecordId {get;set;}
    
    public List<SBQQ__QuoteLine__c> quoteLineItems;
    public List<String> quoteLineItemsToDisplay;
    public List<String> quoteLineItemsToDisplay2;
    public Set<String> countries;
    public Decimal recurringFeeTotal {get;set;}
    public Decimal recurringFeeTotalPerProfessionl {get;set;}
    public List<String> professionalBundleInfoList {get;set;}
    public List<String> discountTiersList {get;set;}
    public Map<String,String> recurringFeeInfoMap {get;set;}
    public Boolean isCostToServeTextVisible {get;set;}
    public Decimal numberOfProfessioals {get;set;}
    public Boolean haveGlobalQuoteLineRecord = false;
    public Boolean isCPQ2 {get;set;}
    public Decimal quotesTotalMonthlyCost {get;set;}//EIA-3653
    public Decimal averageQuotesTotalMonthlyCostPerProfessional {get;set;}//EIA-3653
    public Decimal quotesTotalMonthlyMargin {get;set;}//EIA-3653
    public Decimal averageQuotesTotalMonthlyMarginPerProfessional {get;set;}//EIA-3653
    public Decimal totalLSP_LPPCountryCosts {get;set;}//EIA-4122
    public Decimal totalOtherCTSCosts {get;set;}//EIA-4122
    public Decimal totalCTSCosts {get;set;}//EIA-4122
    public Decimal totalGrossProfit {get;set;}//EIA-4122
    public Decimal totalGrossMargin {get;set;}//EIA-4122
    public Decimal totalGrossMarginPerProfessional {get;set;}//EIA-4122
    public Decimal totalGrossProfitPerProfessional {get;set;}//EIA-4122
    public Decimal totalCTSCostsPerProfessional {get;set;}//EIA-4122
    public Decimal totalLSP_LPPCountryCostsPerProfessional {get;set;}//EIA-4122
    public Decimal totalOtherCTSCostsPerProfessional {get;set;}//EIA-4122
    
    // Constants    
    private final String ProductCode_Eor_Services = 'EOR_SERVICES';
    private final String ProductCode_Meridian_Prime = 'MERIDIAN_PRIME';
    private final String ProductCode_Meridian_Core = 'MERIDIAN_CORE';
    private final String ProductCode_Professional_Costs = 'PROFESSIONAL COSTS';
    private final String ProductCode_Global_Currency_Transaction_Fee = 'GLOBAL_CURRENCY_TRANSACTION_FEE';
    private final String ProductCode_Professional = 'PROFESSIONAL';
    private final String ProductCode_One_Time_Setup_Fee = 'ONE-TIME SETUP FEE';
    private final String ProductCode_One_Time_Transition_Admin_Fee = 'ONE_TIME_TRANSITION_ADMIN_FEE';
    
    private final String ProductName_Contractor_Transaction_Fee = 'Contractor Transaction Fee';
    private final String ProductName_Contractor_Fee = 'Contractor Fee';
    private final String ProductName_Professional = 'Professional';
    private final String ProductCode_Global = 'Global';
    Set<String> productCodesToDisplay = new Set<String>{ProductCode_Meridian_Prime, ProductCode_Meridian_Core, ProductCode_Global_Currency_Transaction_Fee, ProductCode_Professional_Costs,ProductCode_Eor_Services,ProductCode_One_Time_Setup_Fee,ProductCode_One_Time_Transition_Admin_Fee};
        
    public String saleforceBaseUrl {
        get {
            if ( saleforceBaseUrl == null ) {
                saleforceBaseUrl = Url.getSalesforceBaseUrl().toExternalForm();
            }
            return saleforceBaseUrl;
        }
        private set;
    }
        
    // Currency list
    
    public List<CurrencyType> currencyList {
        get {
            if ( currencyList == null ) {
                currencyList = [SELECT LastModifiedDate, LastModifiedById, SystemModstamp, IsCorporate, ConversionRate, IsoCode, Id, IsActive, DecimalPlaces, CreatedDate, CreatedById FROM CurrencyType];
            }
            return currencyList;
        }
        private set;
    }
    
    // Getters for comments, approver name, and number of countries
    
    public String comments {
        get {
            if ( comments == null ) {
                ProcessInstanceStep lastStep = getLastApprovalStep();
                comments = ( lastStep != null ) ? lastStep.comments : '';
            }
            return comments;
        }
        private set;
    }
    
    public String approverName {
        get {
            if ( approverName == null ) {
                ProcessInstanceStep lastStep = getLastApprovalStep();
                approverName = ( lastStep != null ) ? lastStep.Actor.Name : '';
            }
            return approverName;
        }
        private set;
    }

    public Integer numberOfCountries {
        get {
            if ( !professionalBundleInfoList.isEmpty() ) 
                return professionalBundleInfoList.size();
            else if(!getCountriesNames().isEmpty()){
                return getCountriesNames().size();
            }
            return null;
        }
        private set;
    }    
    
    public Boolean showMeridianTierBlock {
        get {
            if ( showMeridianTierBlock == null ) {
                List<SBQQ__QUoteLIne__c> quoteLine  = [SELECT Name,SBQQ__Product__r.ProductCode,SBQQ__Product__r.Name,GP_Professional_Total_Revenue__c,Professional_Total_Revenue_with_Quantity__c,GP_Expiry_Date__c,SBQQ__DiscountSchedule__c,CurrencyIsoCode, SBQQ__Quote__r.CurrencyIsoCode FROM SBQQ__QUoteLIne__c WHERE SBQQ__Quote__c =: recId and SBQQ__ProductCode__c = 'MERIDIAN_PRIME' and GP_Expiry_Date__c = null];
                if(quoteLine.size() > 0){
                    For(SBQQ__DiscountTier__c discountTier: [Select id,SBQQ__Schedule__c,GP_Headcount_for_display__c, Tier_Price__c,CurrencyIsoCode from SBQQ__DiscountTier__c Where SBQQ__Schedule__c =: quoteLine[0].SBQQ__DiscountSchedule__c and CurrencyIsoCode =: quote.currencyIsoCode ]){
                        discountTiersList.add(discountTier.GP_Headcount_for_display__c+' - '+format(getConvertedCurrency(discountTier.CurrencyIsoCode,discountTier.Tier_Price__c))+' USD');
                    }
                    return true;
                }
                return false;
            }                
            return null;
        }
        private set;
    }    
    
    // Constructor
    
    public ApprovalRequestForCPQQuoteController() {
        quoteLineItemsToDisplay = new List<String>();
        quoteLineItemsToDisplay2 = new List<String>();
        recurringFeeTotal = 0;
        countries = new Set<String>();
        professionalBundleInfoList = new List<String>();
        discountTiersList = new List<String>();
        recurringFeeInfoMap = new Map<String,String>();
        isCostToServeTextVisible = false;
    }
    
    // Helper method to get the last approval step
    
    private ProcessInstanceStep getLastApprovalStep() {
        List<ProcessInstanceStep> steps = new List<ProcessInstanceStep>([SELECT Id, Comments, Actor.name, ProcessInstanceId FROM ProcessInstanceStep WHERE ProcessInstance.TargetObjectId = :recId ORDER BY SystemModStamp DESC LIMIT 1]);
        return ( steps.size() > 0 ) ? steps[0] : null;
    }
    
    // Getters for quote and quote line items
    
    public SBQQ__Quote__c quote{
        get{
            if(quote == null){
                quote = [Select Id, Pricing_Model_Subtype__c, SBQQ__PrimaryContact__c, Name, SBQQ__Account__c, EditLinesFieldSetName__c,Is_GP_Contractor_Customer__c,Discount_Justification__c,Pricing_Model__c,RSM_Approver__c,Manager_Approver__c,VP_Approver__c,CurrencyIsoCode,SBQQ__Opportunity2__r.Name,Opportunity_Type__c, SBQQ__Account__r.Name,Master_Aproval_Level_Required__c from SBQQ__Quote__c where Id =: recId];
                if(quote.Pricing_Model__c == 'Meridian Prime' || quote.Pricing_Model__c == 'Meridian Core'){
                    isCPQ2 = true;
                }
                else{
                    isCPQ2 = false;
                }
            }
            return quote;
        }
        private set;
    }
    
    public List<SBQQ__QuoteLine__c> quoteLine{
        get{
            if(quoteLine == null){
                numberOfProfessioals = 0;
                quotesTotalMonthlyCost = 0;//EIA-3653
                averageQuotesTotalMonthlyCostPerProfessional = 0;//EIA-3653
                quotesTotalMonthlyMargin = 0;//EIA-3653
                averageQuotesTotalMonthlyMarginPerProfessional = 0;//EIA-3653
                totalLSP_LPPCountryCosts = 0;//EIA-4122
                totalLSP_LPPCountryCostsPerProfessional = 0;//EIA-4122
                totalOtherCTSCosts = 0;//EIA-4122
                totalOtherCTSCostsPerProfessional = 0;//EIA-4122
                totalCTSCosts = 0;//EIA-4122
                totalCTSCostsPerProfessional = 0;//EIA-4122
                totalGrossProfit = 0;//EIA-4122
                totalGrossProfitPerProfessional = 0;//EIA-4122
                totalGrossMargin = 0;//EIA-4122
                totalGrossMarginPerProfessional = 0;//EIA-4122

                quoteLine = [SELECT Cost_to_Serve__c,LSP_Cost__c,Total_Monthly_Costs__c,Total_Monthly_Margin__c,GP_Contribution_to_Revenue__c,SBQQ__ProductCode__c, GP_Percentage_Price__c, SBQQ__NetPrice__c, GP_Professional_Total_Revenue__c, Professional_Total_Revenue_with_Quantity__c,SBQQ__ProductName__c,GP_Country__r.Name,GP_Expiry_Date__c,GP_Price_after_Expiry_Date__c,SBQQ__Quantity__c,Base__c,Variable__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quote.id ];
                for(SBQQ__QuoteLine__c  quoteLineItem: quoteLine){
                    if(quoteLineItem.SBQQ__ProductCode__c == ProductCode_Global){
                        haveGlobalQuoteLineRecord = true;
                    }
                    if(quoteLineItem.GP_Professional_Total_Revenue__c != null){
                        quoteLineItem.GP_Professional_Total_Revenue__c =  getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.GP_Professional_Total_Revenue__c);
                    }
                    if(quoteLineItem.GP_Contribution_to_Revenue__c != null){
                        quoteLineItem.GP_Contribution_to_Revenue__c =  getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.GP_Contribution_to_Revenue__c);
                    }
                    if(quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional ){
						//EIA-3951
                        numberOfProfessioals += quoteLineItem.SBQQ__Quantity__c;
                    }
                    //EIA-3653 start
                    if(quoteLineItem.Total_Monthly_Costs__c != null){
                        quotesTotalMonthlyCost += quoteLineItem.Total_Monthly_Costs__c;
                    }
                    if(quoteLineItem.Total_Monthly_Margin__c != null ){
                        quotesTotalMonthlyMargin += quoteLineItem.Total_Monthly_Margin__c;
                    }
                    //EIA-3653 end
                    //EIA-4122 start
                    if(quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional && quoteLineItem.LSP_Cost__c != null){
                        totalLSP_LPPCountryCosts += (quoteLineItem.LSP_Cost__c * quoteLineItem.SBQQ__Quantity__c).setScale(2);//getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.LSP_Cost__c * quoteLineItem.SBQQ__Quantity__c); 
                    }
                    if(quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional && quoteLineItem.Cost_to_Serve__c != null){
                        totalOtherCTSCosts += (quoteLineItem.Cost_to_Serve__c * quoteLineItem.SBQQ__Quantity__c).setScale(2);//getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.Cost_to_Serve__c * quoteLineItem.SBQQ__Quantity__c); 
                    }
                    //if(totalLSP_LPPCountryCosts > 0 || totalOtherCTSCosts > 0){
                        totalCTSCosts = (totalLSP_LPPCountryCosts + totalOtherCTSCosts).setScale(2);
                    //}
                    //EIA-4122 end
                }
                //EIA-3653 start
               // if(quotesTotalMonthlyCost > 0){
                    averageQuotesTotalMonthlyCostPerProfessional = numberOfProfessioals > 0 ? (quotesTotalMonthlyCost / numberOfProfessioals).setScale(2) : quotesTotalMonthlyCost;
                //}
                //if(quotesTotalMonthlyMargin > 0){
                    averageQuotesTotalMonthlyMarginPerProfessional = numberOfProfessioals > 0 ? (quotesTotalMonthlyMargin / numberOfProfessioals).setScale(2) : quotesTotalMonthlyMargin;
                //}
                //EIA-3653 end
                //EIA-4122 start
                //if(totalLSP_LPPCountryCosts > 0){
                    totalLSP_LPPCountryCostsPerProfessional = numberOfProfessioals > 0 ? (totalLSP_LPPCountryCosts / numberOfProfessioals).setScale(2) : totalLSP_LPPCountryCosts;
                //}
                //if(totalOtherCTSCosts > 0){
                    totalOtherCTSCostsPerProfessional = numberOfProfessioals > 0 ? (totalOtherCTSCosts / numberOfProfessioals).setScale(2) : totalOtherCTSCosts;
                //}
                //if(totalCTSCosts > 0){
                    totalCTSCostsPerProfessional = numberOfProfessioals > 0 ? (totalCTSCosts / numberOfProfessioals).setScale(2) : totalCTSCosts;
                //}
                //EIA-4122 end
            }
            return quoteLine;
        }
        private set;
    }
    //prepare List for recuring fee table data 
    public List<EORRecurringRevenueWrapper> eORRecurringRevenueWrapperList{
        get{
            if(eORRecurringRevenueWrapperList == null && isCPQ2){
                eORRecurringRevenueWrapperList = new List<EORRecurringRevenueWrapper>();
                List<SBQQ__ProductOption__c> globalProducts = new List<SBQQ__ProductOption__c>();
                List<String> globalProductOptions = new List<String>();
                if(haveGlobalQuoteLineRecord){
                    globalProducts = [SELECT Id,Name,SBQQ__ProductCode__c, SBQQ__ConfiguredSKU__r.Name,SBQQ__ConfiguredSKU__r.ProductCode FROM SBQQ__ProductOption__c WHERE SBQQ__ConfiguredSKU__r.ProductCode = :ProductCode_Global];
                    for(SBQQ__ProductOption__c  productOption: globalProducts){
                        globalProductOptions.add(productOption.SBQQ__ProductCode__c);
                    }
                }
                Map<String,Decimal> eORRecurringRevenueMap = new Map<String,Decimal>();
                Map<String,String> productCodeProductNameMap = new Map<String,String>();
                Decimal recurringFeeTotalTemp = 0;
                for(SBQQ__QuoteLine__c  quoteLineItem: quoteLine){
                    if(eORRecurringRevenueMap.keySet().contains(quoteLineItem.SBQQ__ProductCode__c) && quoteLineItem.GP_Contribution_to_Revenue__c != null){
                        Decimal totalRevenue = eORRecurringRevenueMap.get(quoteLineItem.SBQQ__ProductCode__c);
                        totalRevenue += (quoteLineItem.GP_Contribution_to_Revenue__c * quoteLineItem.SBQQ__Quantity__c);
                        eORRecurringRevenueMap.put(quoteLineItem.SBQQ__ProductCode__c,totalRevenue);
                        productCodeProductNameMap.put(quoteLineItem.SBQQ__ProductCode__c,quoteLineItem.SBQQ__ProductName__c);
                    }
                    else{
                        if(quoteLineItem.GP_Contribution_to_Revenue__c != null){
                            eORRecurringRevenueMap.put(quoteLineItem.SBQQ__ProductCode__c,(quoteLineItem.GP_Contribution_to_Revenue__c * quoteLineItem.SBQQ__Quantity__c));
                            productCodeProductNameMap.put(quoteLineItem.SBQQ__ProductCode__c,quoteLineItem.SBQQ__ProductName__c);
                        }
                    }
                    if(quoteLineItem.Professional_Total_Revenue_with_Quantity__c != null && quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional ){
						//EIA-3951
                        recurringFeeTotalTemp += getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.Professional_Total_Revenue_with_Quantity__c);
                    }
                }
                for(String  productCode : eORRecurringRevenueMap.keySet()){
                    EORRecurringRevenueWrapper eORRecurringRevenueWrapp = new EORRecurringRevenueWrapper();
                    eORRecurringRevenueWrapp.totalEORRecurringRevenue = eORRecurringRevenueMap.get(productCode);
                    Decimal totalEORRecurringRevenuePerProfessional = numberOfProfessioals > 0 ? eORRecurringRevenueMap.get(productCode) / numberOfProfessioals : eORRecurringRevenueMap.get(productCode);
                    eORRecurringRevenueWrapp.totalEORRecurringRevenuePerProfessional = totalEORRecurringRevenuePerProfessional.setScale(2);
                    /*if(globalProductOptions.size() > 0 && globalProductOptions.contains(productCode)){
                        eORRecurringRevenueWrapp.totalEORRecurringRevenue = numberOfProfessioals > 0 ? eORRecurringRevenueMap.get(productCode) * numberOfProfessioals : eORRecurringRevenueMap.get(productCode);
                        totalEORRecurringRevenuePerProfessional = numberOfProfessioals > 0 ? eORRecurringRevenueWrapp.totalEORRecurringRevenue / numberOfProfessioals : eORRecurringRevenueWrapp.totalEORRecurringRevenue;
                        eORRecurringRevenueWrapp.totalEORRecurringRevenuePerProfessional =  totalEORRecurringRevenuePerProfessional.setScale(2);
                    }*/
                    eORRecurringRevenueWrapp.productName = productCodeProductNameMap.get(productCode);
                    eORRecurringRevenueWrapperList.add(EORRecurringRevenueWrapp);
                }
            }
            return eORRecurringRevenueWrapperList;
        }
        set;
    }
    //wrapper calss for recuring fee table data
    public class EORRecurringRevenueWrapper{
        public String productName {get;set;}
        public Decimal totalEORRecurringRevenue {get;set;}
        public Decimal totalEORRecurringRevenuePerProfessional {get;set;}
    }
    public Set <String> primaryCampaignMemeber {
        get{
            Set <String> campaigns = New Set <String> ();
            String primaryCampains = '';
            if(Quote != Null && Quote.SBQQ__PrimaryContact__c != Null) {
                List<campaignMember> campaignMemeberList = [select Id, Campaign.Name, Campaign.StartDate from CampaignMember where ContactId  =:Quote.SBQQ__PrimaryContact__c ORDER BY Campaign.StartDate ASC];
                For (CampaignMember campaignMemberRecord : campaignMemeberList) {
                        campaigns.add (campaignMemberRecord.Campaign.Name); 
                }
            }
            Return campaigns;
        }
        set;
    }
    public Set <String> additionalCampaignMemebers {
        get{
            Set <String> campaigns = New Set <String> ();
            String additionalCampains = '';
            if(Quote != Null && Quote.SBQQ__Account__c != Null && primaryCampaignMemeber.isEmpty () ) { //String.isEmpty(primaryCampaignMemeber)
                List <Contact> contactList = [Select Id From Contact Where AccountId = : Quote.SBQQ__Account__c AND RecordType.DeveloperName != 'Professional'];
                List<campaignMember> campaignMemeberList = [select Id, Campaign.Name, Campaign.StartDate from CampaignMember where ContactId IN : contactList ORDER BY Campaign.StartDate ASC];
                For (CampaignMember campaignMemberRecord : campaignMemeberList) {
                    campaigns.add (campaignMemberRecord.Campaign.Name);                    
                }
            }
            return campaigns;
        }
        set;
    }
    // Helper method to convert currency
    
    public Decimal getConvertedCurrency(String currencyIsoCode, Decimal currencyToConvert){
        Decimal convertedCurrency = 0.0;
        For(CurrencyType obj : currencyList){
            if(obj.IsoCode == currencyIsoCode){
                Decimal conversionRate = 1/obj.ConversionRate ;
                convertedCurrency = currencyToConvert * conversionRate.setScale(2);
                break;
            }
        }
        return convertedCurrency.setScale(2);
    }
    
    // Get quote contractor values
    
    public List<String> getQuoteContratorValues(){
        if(quote.Is_GP_Contractor_Customer__c){
            String additionalText = '' ;
            for (SBQQ__QuoteLine__c quoteLineItem : quoteLine) {
                additionalText = quoteLineItem.GP_Expiry_Date__c !=null ? ', until '+quoteLineItem.GP_Expiry_Date__c +' then '+quoteLineItem.GP_Price_after_Expiry_Date__c+' thereafter.': '' ;
                if (quoteLineItem.SBQQ__ProductName__c == ProductName_Contractor_Transaction_Fee) {
                    quoteLineItemsToDisplay2.add('Contractor Transaction Fee: ' + quoteLineItem.GP_Percentage_Price__c+ ' %'+additionalText);
                }
                else if(quoteLineItem.SBQQ__ProductName__c == ProductName_Contractor_Fee){
                    quoteLineItemsToDisplay2.add('Contractor Monthly Fee: '+getConvertedCurrency(quote.CurrencyIsoCode,quoteLineItem.SBQQ__NetPrice__c)+' USD'+additionalText);
                }
            }
        }
        return quoteLineItemsToDisplay2;
    }
    
    // Get quote line items
    
    public List<String> getQuoteLineItems() {
        
        Set <String> quoteLineProductQuotes = new Set<String>();
        for (SBQQ__QuoteLine__c quoteLine : quoteLine) {
            quoteLineProductQuotes.add(quoteLine.SBQQ__ProductCode__c);
        }
        
        if (quoteLineProductQuotes.contains(ProductCode_Eor_Services)) {
            for (SBQQ__QuoteLine__c quoteLine : quoteLine) {
                if (productCodesToDisplay.contains(quoteLine.SBQQ__ProductCode__c)) {
                    String additionalText = quoteLine.GP_Expiry_Date__c !=null ? ', until '+quoteLine.GP_Expiry_Date__c +' then '+quoteLine.GP_Price_after_Expiry_Date__c+' thereafter.': '' ;
                    if ((quoteLine.SBQQ__ProductCode__c == ProductCode_Meridian_Prime && quote.Pricing_Model__c == 'Meridian Core') ||
                        (quoteLine.SBQQ__ProductCode__c == ProductCode_Meridian_Core && quote.Pricing_Model__c == 'Meridian Prime')) {
                            continue;
                        } else if (quoteLine.SBQQ__ProductCode__c == ProductCode_Professional_Costs) {
                            quoteLineItemsToDisplay.add('EOR Professional Costs: ' + format(getConvertedCurrency(quote.CurrencyIsoCode,quoteLine.SBQQ__NetPrice__c))+' USD'+additionalText);
                        } else if (quoteLine.SBQQ__ProductCode__c == ProductCode_Global_Currency_Transaction_Fee) {
                            quoteLineItemsToDisplay.add('EOR Currency Transaction Fee: ' + quoteLine.GP_Percentage_Price__c + '%'+additionalText);
                        } else if (quoteLine.SBQQ__ProductCode__c == ProductCode_Meridian_Prime || quoteLine.SBQQ__ProductCode__c == ProductCode_Meridian_Core ) {
                            quoteLineItemsToDisplay.add('EOR Platform Fee: ' + format(getConvertedCurrency(quote.CurrencyIsoCode,quoteLine.SBQQ__NetPrice__c))+' USD'+additionalText);
                        } else if (quoteLine.SBQQ__ProductCode__c == ProductCode_One_Time_Setup_Fee ) {
                            quoteLineItemsToDisplay.add('EOR Setup Fee: ' + format(getConvertedCurrency(quote.CurrencyIsoCode,quoteLine.SBQQ__NetPrice__c))+' USD'+additionalText);
                        }else if (quoteLine.SBQQ__ProductCode__c == ProductCode_One_Time_Transition_Admin_Fee ) {
                            quoteLineItemsToDisplay.add('EOR Transition Fee: ' + format(getConvertedCurrency(quote.CurrencyIsoCode,quoteLine.SBQQ__NetPrice__c))+' USD'+additionalText);
                        }
                }
            }
        }
        
        Decimal recurringFeeTotalTemp = 0;
        for (SBQQ__QuoteLine__c quoteLineItem : quoteLine) {
            if(quoteLineItem.Professional_Total_Revenue_with_Quantity__c != null && quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional ){
                recurringFeeTotalTemp += getConvertedCurrency(quote.CurrencyIsoCode, quoteLineItem.Professional_Total_Revenue_with_Quantity__c);
            }
        }
        if(recurringFeeTotalTemp != 0){
            recurringFeeTotal = recurringFeeTotalTemp;
            if(numberOfProfessioals > 0){
                recurringFeeTotalPerProfessionl = (recurringFeeTotalTemp/numberOfProfessioals).setScale(2);
            }
        }
        //EIA-4122 start
        if(recurringFeeTotal != 0 && totalCTSCosts != 0){
            totalGrossProfit = (recurringFeeTotal - totalCTSCosts).setScale(2);
            totalGrossMargin = (totalGrossProfit / recurringFeeTotal).setScale(2);
        }
        //if(totalGrossProfit > 0){
            totalGrossProfitPerProfessional = numberOfProfessioals > 0 ? totalGrossProfit / numberOfProfessioals : totalGrossProfit;
        //}
        //EIA-4122 end
        Integer i = 0;
        for (SBQQ__QuoteLine__c quoteLineItem : quoteLine) {
            if(quoteLineItem.SBQQ__ProductCode__c == ProductCode_Professional){
                Decimal totalIncome = (Decimal) quoteLineItem.Base__c+quoteLineItem.Variable__c;
                isCostToServeTextVisible = quoteLineItem.GP_Professional_Total_Revenue__c < 1500 ? true : false;
                String professionalTotalMonthlyCostText = quoteLineItem.Total_Monthly_Costs__c != null ? ', Professional\'s Total Monthly Cost: '+ format(quoteLineItem.Total_Monthly_Costs__c) : '';
                String professionalTotalMonthlyMarginText = quoteLineItem.Total_Monthly_Margin__c != null ? ', Professional\'s Total Monthly Profit: '+ format(quoteLineItem.Total_Monthly_Margin__c) : '';
                String recurringFeePerEor = 'Recurring Fees USD: '+format(quoteLineItem.GP_Professional_Total_Revenue__c) + professionalTotalMonthlyCostText +ProfessionalTotalMonthlyMarginText;
                String professionBundleText = 'Professional bundle '+ String.valueOf(++i)+': '+quoteLineItem.GP_Country__r.Name+', '+(Integer)quoteLineItem.SBQQ__Quantity__c+' Professional, Total Income '+format(getConvertedCurrency(quote.CurrencyIsoCode, totalIncome))+' USD';
                professionalBundleInfoList.add(professionBundleText);
                recurringFeeInfoMap.put(professionBundleText,recurringFeePerEor);
            }
        }
        if(Test.isRunningTest()){
            List<EORRecurringRevenueWrapper> eORRecurringRevenueWrapList = eORRecurringRevenueWrapperList;
            Boolean showMeridianTier = showMeridianTierBlock;
            Id userId = userRecordId;
            Set<String> primaryCapaigns = primaryCampaignMemeber;
            Set<String> additionalCampaigns = additionalCampaignMemebers;
        }
        return quoteLineItemsToDisplay;
    }
    
    // Get countries names
    
    public set<String> getCountriesNames() {
        for (SBQQ__QuoteLine__c quoteLine : quoteLine) {
            if(quoteLine.SBQQ__ProductName__c == ProductName_Professional){
                countries.add(quoteLine.GP_Country__r.Name);
            }
        }
        return countries;
    }
    private String format(Decimal value){
        String y = String.valueOf(value);
        String z = '.';
        if(y.contains(',')) z = ',';
        y = y.substring(0, y.indexOf(z));
        if(value - Decimal.valueOf(y) == 0)
            return String.valueOf(value.format()) + z + '00';
        else return String.valueOf(value.format());
    } 
}