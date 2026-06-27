@isTest
public class TruckLoadingListController_Test {

    @isTest
    public static void testInitialize() {
        String today = Date.today().format();
        
        TruckLoadingListController.DataFetchResult result = new TruckLoadingListController.DataFetchResult();   
        result.truck = '';
        result.workorders = new List<WorkOrder>();
        result.items = new Map<String, List<WorkOrderLineItem>>();
        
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
        
        Account a = new Account(Name='New Account',OwnerId=System.UserInfo.getUserId());
        insert a;
        
        Contact c = new Contact(AccountId=a.Id,FirstName='Billing',LastName='Contact',Email='billing@email.com');
        insert c;
        
        Opportunity o = new Opportunity(Name='New Opp',AccountId=a.Id,Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),
                                        Prevailing_Wages_Check__c=true,Special_Event__c=true,Delivery_Notes__c='',Install_Street_Line_1__c='123 Main St',
                                        Install_Street_Line_2__c='Suite 2',Install_City__c='Indianapolis',Install_State__c='IN',Install_Zip__c='46123',
                                        OwnerId=System.UserInfo.getUserId(),StageName='Delivery Scheduled',CloseDate=Date.today(),Billing_Contact__c=c.Id);
        insert o;
        system.debug(o);
        
        for(Integer i = 0; i < 3; i++) {
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),
                                        Service_Resource_lookup__c=truck.Id,Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0,
                                        StartDate=Date.today());
            wos.add(w);
        }
        insert wos;
        system.debug(wos);
        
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
        
        result = TruckLoadingListController.initialize(truck.Id, today);        
        System.debug(truck.Id + ', ' + today);
        
        System.assertEquals(result.truck, truck.Name);
        System.assertEquals(result.workorders.size(), wos.size());
        System.assertEquals(result.items.size(), items.size());
        
        Test.stopTest();
        
    }
    
}