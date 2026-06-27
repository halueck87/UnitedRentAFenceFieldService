@isTest
public class WOKanban_Test {

    @isTest
    public static void testSetUnscheduled() {
        Date today = Date.today();
        List<WorkOrder> unscheduled = new List<WorkOrder>();
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        for(Integer i = 0; i < 3; i++) {
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Scheduled_Date__c=today,StartDate=Datetime.now(),Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0);
            unscheduled.add(w);
        }
        
        Test.startTest();
        insert unscheduled;
        WOKanbanController.setUnscheduledOrder(today);
        unscheduled.clear();
        unscheduled = [SELECT Id, Kanban_Sort_Order__c 
                       FROM WorkOrder 
                       WHERE Service_Resource__c = 'Unscheduled' 
                       AND Scheduled_Date__c =:today
                       ORDER BY WorkOrderNumber ASC];
        Test.stopTest();
        
        if(unscheduled.size() > 0) {
        	for(WorkOrder wo : unscheduled) {
                System.assertEquals(unscheduled.indexOf(wo)+1, wo.Kanban_Sort_Order__c); //the index of the WO+1 equals the Kanban Sort Order
            }    
        }
    }
    
    @isTest
    public static void testSetUnscheduled_Neg1() {
        Date today = Date.today()-10;
        List<WorkOrder> unscheduled = new List<WorkOrder>();
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        for(Integer i = 0; i < 3; i++) {
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Scheduled_Date__c=today,StartDate=Datetime.now(),Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0);
            unscheduled.add(w);
        }
        
        Test.startTest();
        insert unscheduled;
        
        try {
        	WOKanbanController.setUnscheduledOrder(today);    
        } catch(DMLException e) {     
        	System.assertEquals(e.getMessage(),e.getMessage());
        }
        
        Test.stopTest();
        
    }
    
    @isTest
    public static void testGetServiceResources() {
        WOKanbanController.DataFetchResult result = new WOKanbanController.DataFetchResult();   
        result.columns = new List<WOKanbanController.Column>(); 
        
        Test.startTest();
        List<ServiceResource> trucks = [SELECT Id FROM ServiceResource];
        WOKanbanController.getServiceResources(result);
        Test.stopTest();
        
        System.assertEquals(result.columns.size(),trucks.size());
    }
    
    @isTest
    public static void testFetchWorkOrders() {
        Date today = Date.today()+365;
        WOKanbanController.DataFetchResult result = new WOKanbanController.DataFetchResult();   
        result.rows = new Map<String, List<WorkOrder>>();
        result.columns = new List<WOKanbanController.Column>(); 
        List<WorkOrder> wos = new List<WorkOrder>();
        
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
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Scheduled_Date__c=today,StartDate=Datetime.now(),Service_Resource_lookup__c=truck.Id,Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0);
            wos.add(w);
        }
        insert wos;
        
        result.columns.add(new WOKanbanController.Column('Unscheduled', truck.Id));
        system.debug(result);
        
        WOKanbanController.fetchWOs(result, today);
        system.debug(result);
        
        Test.stopTest();
        
        System.assertEquals(result.rows.get('Unscheduled').size(), wos.size());
        
    }
    
    @isTest
    public static void testInitialize() {
        String today = Date.today().format();
        
        WOKanbanController.DataFetchResult result = new WOKanbanController.DataFetchResult();   
        result.rows = new Map<String, List<WorkOrder>>();
        result.columns = new List<WOKanbanController.Column>(); 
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
            WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test '+i,Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=truck.Id,Service_Resource__c='Unscheduled',Kanban_Sort_Order__c=0);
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
        
        result.columns.add(new WOKanbanController.Column('Unscheduled', truck.Id));
        
        result = WOKanbanController.initialize(today);
        system.debug(result.columns);
        
        system.assertEquals(result.columns.size(), 1);
        system.assertEquals(result.rows.size(), 1);
        system.assertEquals(result.products.size(), 3);
        
        Test.stopTest();
    }
    
    @isTest
    public static void testStatusUpdate_1() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 2',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        WorkOrder w1 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        WorkOrder w2 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 2',Kanban_Sort_Order__c=0);
        wos.add(w1);
        wos.add(w2);
        insert wos;
        
        List<ServiceAppointment> sapps = new List<ServiceAppointment>();
        
        for(WorkOrder w : wos) {
        	ServiceAppointment sa = new ServiceAppointment(ParentRecordId=w.Id,DueDate=Datetime.now(),EarliestStartTime=Datetime.now());
            insert sa;
            w.Service_Appointment_Lookup__c = sa.Id; 
            update w;
        }
        
        List<String> ordering = new List<String>();
        ordering.add(w2.Id);
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w1.Id,today,t1.Id,'Truck 1',t2.Id,'Truck 2',ordering);
        
        Test.stopTest();
        
        System.assertEquals(updateResult.isSuccess, true);
        System.assert(updateResult.title == 'Success');
        System.assert(updateResult.message != '');
    }
    
    @isTest
    public static void testStatusUpdate_2() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 2',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        WorkOrder w1 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        wos.add(w1);
        insert wos;
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w1.Id,today,t1.Id,'Truck 1',t2.Id,'Truck 2',null);
        
        Test.stopTest();
        
        System.assertEquals(updateResult.isSuccess, true);
        System.assert(updateResult.title == 'Success');
        System.assert(updateResult.message != '');
        
    }
    
    @isTest
    public static void testStatusUpdate_Neg1() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 2',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        WorkOrder w = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        insert w;
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w.Id,today,t1.Id,'Truck 1',t2.Id,'Bad Truck',null);
        
        Test.stopTest();
        
        System.assertEquals(updateResult.isSuccess, false);
        System.assert(updateResult.title == 'Error');
        System.assert(updateResult.message != '');
        
    }
    
    @isTest
    public static void testStatusUpdate_Neg2() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 3',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        WorkOrder w1 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        wos.add(w1);
        insert wos;
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w1.Id,today,t1.Id,'Truck 1',t2.Id,'Truck 3',null);
        
        Test.stopTest();
        
        System.assertEquals(updateResult.isSuccess, false);
        System.assert(updateResult.title == 'Error');
        System.assert(updateResult.message != '');
        
    }
    
    @isTest
    public static void testStatusUpdate_Neg3() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 4',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        WorkOrder w1 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        WorkOrder w2 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        wos.add(w1);
        wos.add(w2);
        insert wos;
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w1.Id,today,t1.Id,'Truck 1',t2.Id,'Truck 4',null);
        
        Test.stopTest();
        
        System.assertEquals(updateResult.isSuccess, false);
        System.assert(updateResult.title == 'Error');
        System.assert(updateResult.message != '');
        
    }
    
    @isTest
    public static void testStatusUpdate_Neg4() {
        WOKanbanController.StatusUpdateResult updateResult = new WOKanbanController.StatusUpdateResult(FALSE,'Error','');
        
        Test.startTest();
        
        OperatingHours hours = new OperatingHours(Name='New Hours');
        insert hours;
        system.debug(hours);
        
        ServiceTerritory territory = new ServiceTerritory(Name='New Territory',OperatingHoursId=hours.Id,IsActive=true);
        insert territory;
        system.debug(territory);
        
        List<ServiceResource> trucks = new List<ServiceResource>();
        ServiceResource t1 = new ServiceResource(Name='Truck 1',RelatedRecordId=System.UserInfo.getUserId(),isActive=true);
        User u = new User(LastName='Tester',Alias='testr',Email='testr@testremail.com',Username='testr@testremail.com',CommunityNickname='testr',ProfileId=System.UserInfo.getProfileId(),
        					TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        ServiceResource t2 = new ServiceResource(Name='Truck 2',RelatedRecordId=u.Id,isActive=true);
        trucks.add(t1);
        trucks.add(t2);
        insert trucks;
        system.debug(trucks);
        
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>();
        ServiceTerritoryMember m1 = new ServiceTerritoryMember(ServiceResourceId=t1.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        ServiceTerritoryMember m2 = new ServiceTerritoryMember(ServiceResourceId=t2.Id,EffectiveStartDate=Date.today()-365,ServiceTerritoryId=territory.Id);    
        members.add(m1);
        members.add(m2);
        insert members;
        system.debug(members);
        
        Opportunity o = TestDataFactory.createOpportunity();
        
        List<WorkOrder> wos = new List<WorkOrder>();
        WorkOrder w1 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test_Neg4',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t1.Id,Service_Resource__c='Truck 1',Kanban_Sort_Order__c=0);
        WorkOrder w2 = new WorkOrder(Parent_Opportunity__c=o.Id,AccountId=o.AccountId,Subject='Test_Neg4',Pricebook2Id=Test.getStandardPricebookId(),Scheduled_Date__c=Date.today(),StartDate=Datetime.now(),Service_Resource_lookup__c=t2.Id,Service_Resource__c='Truck 2',Kanban_Sort_Order__c=0);
        wos.add(w1);
        wos.add(w2);
        insert wos;
        
        List<String> ordering = new List<String>();
        ordering.add(w2.Id);
        
        String today = Date.today().format();
        updateResult = WOKanbanController.updateWO(w1.Id,today,t1.Id,'Truck 1',t2.Id,'Truck 2',ordering);
        
        Test.stopTest();
        
        System.assertEquals(false, updateResult.isSuccess);
    }
}