public class NewQuoteFromOppController {
    
    public Opportunity o {get;set;}
    public List<OpportunityLineItem> ols {get;set;}
    public Account a {get;set;}
    public String dString {get;set;}
    public Quote q {get;set;}
    
    public NewQuoteFromOppController() {
        o = [Select Name, Amount, Install_Zip__c, Billing_Contact__c, Pricebook2Id, Hidden_New_Quote_Box__c, Id, AccountId, Install_City__c
             From Opportunity 
             Where Id =: ApexPages.currentPage().getParameters().get('oppId')];
        ols = [SELECT Name, Quantity, ListPrice, UnitPrice, TotalPrice, Product2Id, PriceBookEntryId 
               from OpportunityLineItem  
               Where OpportunityId =: o.Id];
        a = [Select Name From Account Where Id =: o.AccountId]; 
        Date d = system.today();
        dString = d.month() + '/' + d.day() + '/' + d.year();
        
    } 
    
    public PageReference createQuote() {
        try {
            q = new Quote();
            Decimal am = 0;
            if(o.Amount != null) {
                am += o.Amount;
            }
            q.Name = a.Name + '-' + dString + '-' + am;
            system.debug(q.Name);
            if(o.Install_City__c != null && (o.Install_City__c.equals('Chicago') || o.Install_City__c.equals('chicago'))) {
                q.Tax = (o.Amount * .09);
                q.Chicago_Tax__c = true;
                am += q.Tax;
            } 
            q.Minimum_Charge__c = (am * .8);
            q.Date__c = system.today();
            q.ExpirationDate = system.today() + 30;
            q.ContactId = o.Billing_Contact__c;
            q.OpportunityId = o.Id;
            q.Pricebook2Id = o.Pricebook2Id;
            insert q;
            
            createLineItems();
            PageReference pr = new PageReference('/' + q.Id);
            pr.setRedirect(true);
            return pr;
        } catch(DMLException e) {
            
        }
        return null;
    }
    
    public void createLineItems() {
        List<QuoteLineItem> qlis = new List<QuoteLineItem>();
        for(OpportunityLineItem ol : ols) {
            QuoteLineItem qli = new QuoteLineItem();
            qli.Quantity = ol.Quantity;
            qli.UnitPrice = ol.UnitPrice; 
            qli.Product2Id = ol.Product2Id;
            qli.QuoteId = q.Id;
            qli.PricebookEntryId = ol.PriceBookEntryId;
            qlis.add(qli);
        }
        if(qlis.size() > 0) {
            try {
                insert qlis;
            } catch (DMLException e) {
                
            }
        }
        
    }
}