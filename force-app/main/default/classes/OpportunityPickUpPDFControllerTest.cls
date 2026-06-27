@isTest
public class OpportunityPickUpPDFControllerTest {
    @isTest
    public static void myUnitTest() {
        Id scOppId;
        Id standardPriceBookId;
        
        Pricebook2 aPricebook = new  Pricebook2();
        aPricebook.Name = 'Standard Price Book';
        insert aPricebook;
        
        standardPriceBookId = Test.getStandardPricebookId();   
        
        // Creating aProduct
        Product2 aProduct = new Product2();
        aProduct.Name = 'aTestName';
        aProduct.IsActive = true;
        aProduct.Description = 'aDescr';
        insert aProduct;
        
        PriceBookEntry aPricebookEntry = new PriceBookEntry(); 
        aPricebookEntry.Product2Id = aProduct.Id;
        aPricebookEntry.IsActive = true;
        aPricebookEntry.UnitPrice = 10000;
        aPricebookEntry.Pricebook2Id = standardPriceBookId;
        aPricebookEntry.UseStandardPrice = false;
        insert aPricebookEntry;
        
        Account anAccount = new Account();
        anAccount.Name = 'Test Name';
        anAccount.BillingState = 'Wisconsin';
        anAccount.BillingStreet = '123';
        anAccount.BillingCity = 'Madison';
        insert anAccount;
        
        // Creating an test opportunity to work with.
        Opportunity aOpportunity = new Opportunity();
        aOpportunity.Name = 'testOpp1';
        aOpportunity.StageName = 'Closed: Proposal Accepted';
        aOpportunity.CloseDate = System.Today().addDays(30);
        aOpportunity.Pricebook2Id = standardPriceBookId;
        aOpportunity.AccountId = anAccount.Id;
        aOpportunity.Dig_Clear_Date__c = System.now();
        insert aOpportunity;
        
        scOppId = aOpportunity.Id;          
        
        // Creating an OppLineItem for the opp.
        OpportunityLineItem aOppLineItem = new OpportunityLineItem();
        aOppLineItem.OpportunityId = scOppId;
        aOppLineItem.Quantity = 1;
        aOppLineItem.PricebookEntryId = aPricebookEntry.Id;
        aOppLineItem.TotalPrice = 1000;
        insert aOppLineItem;
        
        // Create the PageReference
        PageReference pageReference = Page.OpportunityPickUpPDF;
        Test.setCurrentPage(pageReference);
        
        // Create a standard controller
        ApexPages.StandardController sc = new ApexPages.StandardController(aOpportunity);
        OpportunityPickUpPDFController aController1 = new OpportunityPickUpPDFController(sc); 
        
        Integer lineItemListSize = [SELECT UnitPrice, Description
                                    FROM OpportunityLineItem
                                    WHERE OpportunityId =: scOppId].size();
        
        System.assertEquals(1, lineItemListSize);
        
        
        aOpportunity.Install_Date__c = System.today();
        update aOpportunity;
        
        // Create the PageReference
        PageReference pageReference1 = Page.OpportunityPickUpPDF;
        Test.setCurrentPage(pageReference1);
        // Create a standard controller
        ApexPages.StandardController sc1 = new ApexPages.StandardController(aOpportunity);
        OpportunityPickUpPDFController aController2 = new OpportunityPickUpPDFController(sc1); 
        
        System.assertEquals(System.today().Month() + '/' + System.today().Day() + '/' + System.today().Year(), aController2.installDateStringified);
    }
}