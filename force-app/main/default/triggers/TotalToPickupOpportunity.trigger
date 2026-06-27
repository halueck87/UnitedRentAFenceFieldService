trigger TotalToPickupOpportunity on Opportunity (before update) {
    List<String> oppIds = new List<String>();
    List<OpportunityLineItem> ols = new List<OpportunityLineItem>();
    
    for(Opportunity o : trigger.new) {
        system.debug('here1');
        if(o.Hidden_Update_OLineItems__c) {
            system.debug('here in if');
            oppIds.add(o.Id);
            o.Hidden_Update_OLineItems__c = false;
        }
    }
    system.debug('here2 ' + oppIds);
    ols = [SELECT ID, OpportunityId, Pickup_Quantity__c, Total_On_Site__c, Quantity FROM OpportunityLineItem WHERE OpportunityId IN: oppIds and Job_Type__c NOT IN ('Service', 'Service (Previous)', 'Add More')];
    List<OpportunityLineItem> olsNew = new List<OpportunityLineItem>();
    for(OpportunityLineItem ol : ols) {
        
        ol.Pickup_Quantity__c = ol.Quantity;
        olsNew.add(ol);
        
    }
    system.debug('here2 ' + olsNew);    
    if(olsNew.size() > 0) {
       update olsNew; 
        
    }
}