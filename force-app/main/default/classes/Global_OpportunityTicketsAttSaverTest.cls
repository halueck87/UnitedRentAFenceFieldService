@isTest
public with sharing class Global_OpportunityTicketsAttSaverTest {
	@isTest
    public static void myUnitTest() {
        Account aNewAccount = new Account();
        aNewAccount.Name = 'Test Account Name';
        insert aNewAccount;
        
        Opportunity aNewOpportunity = new Opportunity();
        aNewOpportunity.StageName = 'Closed: Proposal Accepted';
        aNewOpportunity.Name = 'Test Opp Name';
        aNewOpportunity.CloseDate = System.today().addDays(30);
        insert aNewOpportunity;
        
        
        Global_OpportunityTicketsAttachmentSaver.saveAsAttachment(aNewOpportunity.Id, 'deliveryTicket');
        Global_OpportunityTicketsAttachmentSaver.saveAsAttachment(aNewOpportunity.Id, 'serviceCall');
        Global_OpportunityTicketsAttachmentSaver.saveAsAttachment(aNewOpportunity.Id, 'pickUp');
    }
}