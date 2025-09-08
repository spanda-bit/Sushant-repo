@isTest(IsParallel=true)
public class QuoteLineTiers_Test {
    @isTest
    public static void Test1(){
        test.startTest();
        try{
        List<Quote_Line_Tiers__c> quoId=new List<Quote_Line_Tiers__c>();
        List<SBQQ__QuoteLine__c> quoteLineList=new List<SBQQ__QuoteLine__c>();
        Account acc=new Account();
        acc.Name='test account';
        insert acc;
        Contact con=new Contact();
        con.AccountId=acc.id;
        con.LastName='test contact';
        insert con;
        
        SBQQ__Quote__c quo=new SBQQ__Quote__c();
        quo.SBQQ__PriceBook__c =Test.getStandardPricebookId();
        quo.SBQQ__Account__c =acc.id;
        quo.SBQQ__PrimaryContact__c =con.id;
        insert quo;
        Product2 pro=new Product2();
        pro.Name='test';
        pro.QuantityUnitOfMeasure='Each';
        pro.ProductCode='test';
        pro.RSD_Discount__c=2;
        pro.IsActive=true;
        pro.SBQQ__AssetConversion__c='One per unit';
        pro.SBQQ__BatchQuantity__c=100;
        pro.SBQQ__DefaultQuantity__c=100;
        insert pro;
        SBQQ__QuoteLine__c quoLine=new SBQQ__QuoteLine__c();
        quoLine.SBQQ__Quote__c =quo.id;
        quoLine.SBQQ__Quantity__c=2;
        quoLine.SBQQ__NetPrice__c =4000;
        quoLine.SBQQ__Product__c =pro.id;
        quoLine.Monthly_Service_Fee__c=10;
        quoLine.Minimum_Monthly_Service_Fee__c =20;
        quoLine.Monthly_Service_Fee_Tier_Notes__c='test';    
        quoLine.Minimum_Monthly_Service_Fee_Tier_Notes__c ='test';
        insert quoLine;
        quoteLineList.add(quoLine);
        Quote_Line_Tiers__c quotier=new Quote_Line_Tiers__c();
        quotier.Name='tier1';
        quotier.Quote_Line__c=quoLine.id;
        quotier.Lower_Bound__c=1;
        quotier.Upper_Bound__c=2;
        quotier.Monthly_Service_Fee__c=100;
        quotier.Monthly_Service_Fee__c=500;
        insert quotier;
        quoId.add(quotier);
        Quote_Line_Tiers__c quotier2=new Quote_Line_Tiers__c();
        quotier2.Name='tier2';
        quotier2.Quote_Line__c=quoLine.id;
        quotier2.Lower_Bound__c=4;
        quotier2.Upper_Bound__c=15;
        quotier2.Monthly_Service_Fee__c=100;
        quotier2.Monthly_Service_Fee__c=500;
        insert quotier2;
        quoId.add(quotier2);
        }
        catch(Exception ex){
            
        }
        test.stopTest();
    }

}