@IsTest
public class CreateWorkOrder_Test {

    // ─────────────────────────────────────────────
    // Helper: creates a Product2 + standard PricebookEntry
    // and attaches 3 OpportunityLineItems to the given Opportunity
    // ─────────────────────────────────────────────
    private static void addLineItems(Id oppId) {
        Product2 prod = new Product2(Name='Test Product', IsActive=true, Measurement__c='Each');
        insert prod;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id   = prod.Id,
            IsActive     = true,
            UnitPrice    = 100
        );
        insert pbe;

        List<OpportunityLineItem> items = new List<OpportunityLineItem>();
        for(Integer i = 0; i < 3; i++) {
            items.add(new OpportunityLineItem(
                OpportunityId = oppId,
                Product2Id    = prod.Id,
                Quantity      = 1,
                UnitPrice     = 100
            ));
        }
        insert items;
    }

    // ─────────────────────────────────────────────
    // Helper: verifies Service Appointment was created correctly
    // ─────────────────────────────────────────────
    private static void assertServiceAppointment(Id woId, Datetime expectedStart) {
        WorkOrder wo = [SELECT Id, Service_Appointment_Lookup__c 
                        FROM WorkOrder WHERE Id = :woId LIMIT 1];

        System.assertNotEquals(null, wo.Service_Appointment_Lookup__c, 
            'Service_Appointment_Lookup__c should be populated on the Work Order');

        ServiceAppointment sa = [SELECT Id, EarliestStartTime, DueDate, Status, ServiceTerritoryId
                                 FROM ServiceAppointment 
                                 WHERE ParentRecordId = :woId 
                                 AND Status = 'None'
                                 LIMIT 1];

        System.assertNotEquals(null, sa,               'Service Appointment should exist');
        System.assertEquals('None', sa.Status,         'SA Status should be None');
        System.assertEquals(expectedStart, sa.EarliestStartTime, 
            'EarliestStartTime should match WO StartDate');
        System.assertEquals(expectedStart, sa.DueDate, 
            'DueDate should match WO StartDate');
        System.assertEquals(wo.Service_Appointment_Lookup__c, sa.Id,
            'Service_Appointment_Lookup__c should point to the created SA');
    }

    // ─────────────────────────────────────────────
    // Delivery / Install
    // StageName = 'Delivery Scheduled'
    // Expects: Work_Order_Type__c = 'Delivery / Install'
    //          StartDate = Scheduled_Date__c at 8am
    //          EndDate   = Scheduled_Date__c at 10am
    //          Service Appointment created with correct dates
    //          3 Work Order Line Items
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_Delivery() {
        Opportunity o = TestDataFactory.createOpportunity();
        addLineItems(o.Id);

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        WorkOrder wo = [SELECT Id, Work_Order_Type__c, StartDate, EndDate, AccountId,
                               Service_Appointment_Lookup__c
                        FROM WorkOrder
                        WHERE Parent_Opportunity__c = :o.Id
                        LIMIT 1];

        Datetime expectedStart = Datetime.newInstance(o.Scheduled_Date__c, Time.newInstance(8, 0, 0, 0));
        Datetime expectedEnd   = Datetime.newInstance(o.Scheduled_Date__c, Time.newInstance(10, 0, 0, 0));

        System.assertEquals('Delivery / Install', wo.Work_Order_Type__c, 'Work Order Type should be Delivery / Install');
        System.assertEquals(expectedStart, wo.StartDate,  'StartDate should be 8am on the scheduled date');
        System.assertEquals(expectedEnd,   wo.EndDate,    'EndDate should be 10am on the scheduled date');
        System.assertEquals(o.AccountId,   wo.AccountId,  'AccountId should match the Opportunity');

        assertServiceAppointment(wo.Id, expectedStart);

        List<WorkOrderLineItem> items = [SELECT Id FROM WorkOrderLineItem WHERE WorkOrderId = :wo.Id];
        System.assertEquals(3, items.size(), 'Should have created 3 Work Order Line Items');
    }

    // ─────────────────────────────────────────────
    // Partial Pick-Up
    // StageName = 'Partial Pick-Up'
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_PartialPickup() {
        Opportunity o = TestDataFactory.createOpportunity();
        o.StageName      = 'Partial Pick-Up';
        o.Pickup_Date__c = Date.today();
        update o;
        addLineItems(o.Id);

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        WorkOrder wo = [SELECT Id, Work_Order_Type__c, StartDate, EndDate
                        FROM WorkOrder
                        WHERE Parent_Opportunity__c = :o.Id
                        LIMIT 1];

        Datetime expectedStart = Datetime.newInstance(Date.today(), Time.newInstance(8, 0, 0, 0));
        Datetime expectedEnd   = Datetime.newInstance(Date.today(), Time.newInstance(10, 0, 0, 0));

        System.assertEquals('Pick Up',     wo.Work_Order_Type__c, 'Work Order Type should be Pick Up');
        System.assertEquals(expectedStart, wo.StartDate,          'StartDate should be 8am on the pickup date');
        System.assertEquals(expectedEnd,   wo.EndDate,            'EndDate should be 10am on the pickup date');

        assertServiceAppointment(wo.Id, expectedStart);

        List<WorkOrderLineItem> items = [SELECT Id FROM WorkOrderLineItem WHERE WorkOrderId = :wo.Id];
        System.assertEquals(3, items.size(), 'Should have created 3 Work Order Line Items');
    }

    // ─────────────────────────────────────────────
    // Full Pick-Up
    // StageName = 'Full Pick-Up'
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_FullPickup() {
        Opportunity o = TestDataFactory.createOpportunity();
        o.StageName      = 'Full Pick-Up';
        o.Pickup_Date__c = Date.today();
        update o;
        addLineItems(o.Id);

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        WorkOrder wo = [SELECT Id, Work_Order_Type__c
                        FROM WorkOrder
                        WHERE Parent_Opportunity__c = :o.Id
                        LIMIT 1];

        Datetime expectedStart = Datetime.newInstance(Date.today(), Time.newInstance(8, 0, 0, 0));

        System.assertEquals('Pick Up', wo.Work_Order_Type__c, 'Work Order Type should be Pick Up for Full Pick-Up stage');

        assertServiceAppointment(wo.Id, expectedStart);

        List<WorkOrderLineItem> items = [SELECT Id FROM WorkOrderLineItem WHERE WorkOrderId = :wo.Id];
        System.assertEquals(3, items.size(), 'Should have created 3 Work Order Line Items');
    }

    // ─────────────────────────────────────────────
    // Service Call
    // StageName = 'Service Call Scheduled'
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_ServiceCall() {
        Opportunity o = TestDataFactory.createOpportunity();
        o.StageName            = 'Service Call Scheduled';
        o.Service_Call_Date__c = Date.today();
        update o;
        addLineItems(o.Id);

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        WorkOrder wo = [SELECT Id, Work_Order_Type__c, StartDate, EndDate
                        FROM WorkOrder
                        WHERE Parent_Opportunity__c = :o.Id
                        LIMIT 1];

        Datetime expectedStart = Datetime.newInstance(Date.today(), Time.newInstance(8, 0, 0, 0));
        Datetime expectedEnd   = Datetime.newInstance(Date.today(), Time.newInstance(10, 0, 0, 0));

        System.assertEquals('Service Call', wo.Work_Order_Type__c, 'Work Order Type should be Service Call');
        System.assertEquals(expectedStart,  wo.StartDate,          'StartDate should be 8am on the service call date');
        System.assertEquals(expectedEnd,    wo.EndDate,            'EndDate should be 10am on the service call date');

        assertServiceAppointment(wo.Id, expectedStart);

        List<WorkOrderLineItem> items = [SELECT Id FROM WorkOrderLineItem WHERE WorkOrderId = :wo.Id];
        System.assertEquals(3, items.size(), 'Should have created 3 Work Order Line Items');
    }

    // ─────────────────────────────────────────────
    // Null Date Fallback
    // Scheduled date is null — falls back to Datetime.now()
    // SA should still be created
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_NullDate() {
        Opportunity o = TestDataFactory.createOpportunity();
        o.StageName            = 'Service Call Scheduled';
        o.Service_Call_Date__c = null;
        update o;
        addLineItems(o.Id);

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        WorkOrder wo = [SELECT Id, StartDate, EndDate, Service_Appointment_Lookup__c
                        FROM WorkOrder
                        WHERE Parent_Opportunity__c = :o.Id
                        LIMIT 1];

        System.assertNotEquals(null, wo.StartDate, 'StartDate should not be null when scheduled date is missing');
        System.assertNotEquals(null, wo.EndDate,   'EndDate should not be null when scheduled date is missing');
        System.assert(wo.EndDate > wo.StartDate,   'EndDate should be after StartDate');
        System.assertNotEquals(null, wo.Service_Appointment_Lookup__c, 
            'Service Appointment should still be created when date is null');
    }

    // ─────────────────────────────────────────────
    // No Line Items
    // WO and SA should still be created with 0 line items
    // ─────────────────────────────────────────────
    @IsTest
    public static void testCreateWorkOrder_NoLineItems() {
        Opportunity o = TestDataFactory.createOpportunity();

        Test.startTest();
        CreateWorkOrder.createWorkOrder(new List<String>{ o.Id });
        Test.stopTest();

        List<WorkOrder> wos = [SELECT Id, Service_Appointment_Lookup__c 
                               FROM WorkOrder 
                               WHERE Parent_Opportunity__c = :o.Id];
        System.assertEquals(1, wos.size(), 'Work Order should still be created with no line items');
        System.assertNotEquals(null, wos[0].Service_Appointment_Lookup__c,
            'Service Appointment should be created even with no line items');

        List<WorkOrderLineItem> items = [SELECT Id FROM WorkOrderLineItem WHERE WorkOrderId = :wos[0].Id];
        System.assertEquals(0, items.size(), 'Should be 0 Work Order Line Items when Opportunity has no products');
    }
}