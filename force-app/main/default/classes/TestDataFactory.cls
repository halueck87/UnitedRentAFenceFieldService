@isTest
public class TestDataFactory {
    public static Opportunity createOpportunity() {
        Account a = new Account(Name='New Account',OwnerId=System.UserInfo.getUserId());
        insert a;
        
        Contact c = new Contact(AccountId=a.Id,FirstName='Billing',LastName='Contact',Email='billing@email.com');
        insert c;
        
        Opportunity o = new Opportunity(Name='New Opp',AccountId=a.Id,Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),
                                        Prevailing_Wages_Check__c=true,Special_Event__c=true,Delivery_Notes__c='',Install_Street_Line_1__c='123 Main St',
                                        Install_Street_Line_2__c='Suite 2',Install_City__c='Indianapolis',Install_State__c='IN',Install_Zip__c='46123',
                                        OwnerId=System.UserInfo.getUserId(),StageName='Delivery Scheduled',CloseDate=Date.today(),Billing_Contact__c=c.Id);
        insert o;
        return o;
    }
}