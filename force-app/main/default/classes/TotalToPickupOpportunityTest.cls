@isTest
public class TotalToPickupOpportunityTest {

    @isTest
    public static void runTests() {
        Account testa = new Account(
        	Name = 'testA'
        );
        insert testa;
        
        Opportunity o = new Opportunity(
        	AccountId = testa.id,
            Name = 'testo',
            CloseDate = system.today(),
            StageName = 'Closed: Proposal Accepted'
        );
        insert o;
        Product2 prod = new Product2(
        	Name = 'testProd',
            Measurement__c = 'feet'
        );
        insert prod;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10, IsActive = true);
        insert standardPrice;
        
        OpportunityLineItem ol = new OpportunityLineItem(
            OpportunityId = o.Id,
            PriceBookEntryId = standardPrice.Id,
            Quantity = 10,
            Pickup_Quantity__c = 9,
            Job_Type__c = 'Initial Install',
            TotalPrice = 10
        );
        insert ol;
        
        
        o.Hidden_Update_OLineItems__c = true;
        
        update o;
        
        OpportunityLineItem testOl = [Select Pickup_Quantity__c,Quantity From OpportunityLineItem Limit 1];
        
        
        system.assertEquals(testOl.Pickup_Quantity__c, testOl.Quantity);
        
    }
}