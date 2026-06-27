@isTest
public class OpportunityDeliveryTicketPDFCntrlerTest {
    @isTest
    public static void myUnitTest(){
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
        PageReference pageReference = Page.OpportunityDeliveryTicketPDF;
        Test.setCurrentPage(pageReference);
        
        // Create a standard controller
        ApexPages.StandardController sc = new ApexPages.StandardController(aOpportunity);
        OpportunityDeliveryTicketPDFController aController1 = new OpportunityDeliveryTicketPDFController(sc); 
        
        Integer lineItemListSize = [SELECT UnitPrice, Description
                                    FROM OpportunityLineItem
                                    WHERE OpportunityId =: scOppId].size();
        
        System.assertEquals(1, lineItemListSize);
        System.assertEquals(1000, aController1.estimatedTotal);
    }
}