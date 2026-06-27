@isTest(seeAllData=false)
public class NewQuoteFromOppTest {

    @isTest
    public static void runNewQuote() {
        
        Account a = new Account(
        	Name = 'testA'
        );
        insert a;
        Contact c = new Contact(
        	LastName= 'test',
            AccountId = a.Id
        );
        insert c;
        Opportunity o = new Opportunity(
        	Name = 'testO',
            AccountId = a.Id,
            CloseDate = system.today(),
            StageName = 'Closed: Lost',
            Amount = 1,
            Install_City__c = 'Chicago'
            
        );
        
        insert o; 
        PageReference testPr = Page.NewQuoteFromOppPage;
        testPr.getParameters().put('oppId', o.Id);
		Test.setCurrentPage(testPr);
        NewQuoteFromOppController tester = new NewQuoteFromOppController();
        tester.createQuote();
        
        
        Quote q = [Select Name, Date__c, OpportunityId From Quote limit 1];
        
        system.assertEquals(q.OpportunityId, o.Id);
        system.assertEquals(q.Date__c, system.today());
        
    }
}