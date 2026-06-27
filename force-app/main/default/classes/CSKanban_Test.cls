@isTest
public class CSKanban_Test {

    @isTest
    public static void testInitialize() {
        String today = Date.today().format();
        
        CSKanbanController.DataFetchResult result = new CSKanbanController.DataFetchResult();   
        result.columns = new List<CSKanbanController.Column>(); 
        result.products = new List<WorkOrderLineItem>();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        List<WorkOrderLineItem> items = new List<WorkOrderLineItem>();
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        ServiceResource truck = new ServiceResource(Name='Unscheduled',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);    
        insert truck;
        system.debug(truck);
        
        ServiceTerritoryMember member = new ServiceTerritoryMember(ServiceResourceId=truck.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);
        insert member;
        system.debug(member);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        for(Integer i = 0; i < 3; i++) {
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),
                                        Service_Resource_lookup__c=truck.Id,Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0,
                                        StartDate=Date.today());
            wos.add(w);
        }
        insert wos;
        
        Pricebook2 pb = new Pricebook2(Name='New Pricebook',IsActive=true);
        insert pb;
        system.debug(pb);
        
        Product2 prod = new Product2(Name='New Product',IsActive=true,Measurement__c='Each');
        insert prod;
        system.debug(prod);
        
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id=Test.getStandardPricebookId(),Product2Id=prod.Id,IsActive=true,UnitPrice=100);
        insert pbe;
        system.debug(pbe);
        
        for(WorkOrder wo : wos) {
            WorkOrderLineItem i = new WorkOrderLineItem(WorkOrderId=wo.Id,Description='line item',Quantity=1,PricebookEntryId=pbe.Id);
            items.add(i);
        }
        insert items;
        system.debug(items);
        
        result = CSKanbanController.initialize(today);
        system.debug(result.columns);
        
        system.assertEquals(result.columns.size(), 7);
        system.assertEquals(result.products.size(), 3);
        
        Test.stopTest();
    }
    
}