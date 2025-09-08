@isTest(IsParallel=false)
public class AccountAddendumControllerTest {
    
    @TestSetUp
    static void setUp(){
        Country__c country = TestDataFactory.createCountry(True);
    }
    
	@isTest
    public static void testingAcctAddendum(){
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Account_Type_Defined__c = 'Non Profit';
        acc.CurrencyIsoCode = 'USD';
        acc.BillingCity = 'Boston';
        acc.BillingCountry = 'United States';
        acc.BillingState = 'New York';
        acc.BillingStreet = 'Broadway 12';
        acc.Website = 'www.google.com';
        acc.Industry = 'Transportation ';
        insert acc;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        Pricebook2 pbk1 = new Pricebook2 (Name='Test Pricebook Entry 1',Description='Test Pricebook Entry 1', 
                                          isActive=true);
    	insert pbk1;
        
        Product2 prod = new Product2(Name='Product 1',Family='Fam 1', IsActive=true);
    	insert prod;
        
        PricebookEntry pbe1 = new PricebookEntry (Product2Id=prod.id, Pricebook2ID=pricebookId,
                                                 UnitPrice=50, isActive=true);
        insert pbe1;
        
        PricebookEntry pbe = new PricebookEntry (Product2Id=prod.id, Pricebook2ID=pbk1.Id,
                                                 UnitPrice=50, isActive=true);
    	insert pbe;
		
        List<Product2> productListForSave = new List<Product2>();
        productListForSave.add(prod);
        
        
        AccountAddendumController.getActivePriceBooks();
        List<Product2> productList = AccountAddendumController.getActiveProducts(pbk1.id);
        AccountAddendumController.savePPSRecords(productListForSave,pbk1.id,acc.id);
    }
}