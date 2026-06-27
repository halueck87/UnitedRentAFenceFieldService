public class OpportunityDeliveryTicketPDFController {
    public Opportunity selectedOpportunity {get;set;} 
    public List<OpportunityLineItem> oppLineItems {get;set;} 
    public Decimal estimatedTotal {get;set;}
    public String billingAddress {get;set;}
    public Date digDate {get;set;}
    public String digDateTime {get;set;}
    
    public OpportunityDeliveryTicketPDFController(ApexPages.StandardController sc) {
        Opportunity scOpp = (Opportunity)sc.getRecord();
        estimatedTotal = 0;
        
        selectedOpportunity = [SELECT Id, Account.Name, Account.BillingStreet, Account.BillingCity, Account.BillingState, Account.BillingPostalCode, Cross_street__c, Install_City__c, Install_State__c,
                               Install_Street_Line_1__c, Install_Street_Line_2__c, Install_Zip__c, Key_Contact__c, Key_Contact__r.Name, Key_Contact__r.Email, Key_Contact__r.Phone, Key_Contact__r.Fax,
                               Install_date__c, Owner.Name, Dig_Clear_Date__c, Point_of_Interest__c, Pickup_Date__c, Delivery_Notes__c
                               FROM Opportunity
                               WHERE Id =: scOpp.id];
         if (selectedOpportunity.Dig_Clear_Date__c != null) {
            digDate = date.newInstance(selectedOpportunity.Dig_Clear_Date__c.year(), selectedOpportunity.Dig_Clear_Date__c.month(), selectedOpportunity.Dig_Clear_Date__c.day());
        }
        
        if(selectedOpportunity.Dig_Clear_Date__c != null) {
            digDateTime = selectedOpportunity.Dig_Clear_Date__c.format().right(8);
        }
        
        
        billingAddress = '';
        if(selectedOpportunity.Account.BillingStreet != null) {
            billingAddress += selectedOpportunity.Account.BillingStreet;
        }
        
        if (selectedOpportunity.Account.BillingCity != null) {
            billingAddress += ' ' + selectedOpportunity.Account.BillingCity;          
        }  
        
        if (selectedOpportunity.Account.BillingState != null) {
            billingAddress += ' ' + selectedOpportunity.Account.BillingState;  
        }
        
        if (selectedOpportunity.Account.BillingPostalCode != null) {
            billingAddress += ' ' + selectedOpportunity.Account.BillingPostalCode;  
        }
        
        
        
        oppLineItems = [SELECT Name, UnitPrice, Description, Quantity, Measurement__c, Unit_Conversion_Order__c, Product2.Name
                        FROM OpportunityLineItem
                        WHERE OpportunityId =: scOpp.Id And Measurement__c != null];
        
        for(OpportunityLineItem lineItem : oppLineItems) {
            estimatedTotal += lineItem.UnitPrice;
        }             
    } 
}