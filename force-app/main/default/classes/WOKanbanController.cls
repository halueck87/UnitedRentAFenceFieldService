public class WOKanbanController {

    public static final String WO_MOVED = '{1} was moved successfully from {3} to {5} and column ordering was updated.';
    
    public class Column {
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String id {get;set;}
        
        public Column(String Name, String Id) {
            this.name = Name;
            this.id = Id;
        }
    }

    @AuraEnabled
    public static DataFetchResult initialize(String schedDate) {
        Date input = Date.parse(schedDate);
        
        DataFetchResult result = new DataFetchResult(); 
        setUnscheduledOrder(input);
        getServiceResources(result);
        fetchWOs(result, input);
        fetchProducts(result, input);
        return result;
    }

    public class DataFetchResult {
        @AuraEnabled public List<Column> columns {get;set;}
        @AuraEnabled public Map<String, List<WorkOrder>> rows {get;set;}
        @AuraEnabled public List<WorkOrderLineItem> products {get;set;}
    }

    public class StatusUpdateResult {
        @AuraEnabled public Boolean isSuccess {get;set;}        
        @AuraEnabled public String title {get;set;}        
        @AuraEnabled public String message {get;set;}
        
        public StatusUpdateResult(Boolean isSuccess, String title, String message) {
            this.isSuccess = isSuccess;
            this.title = title;
            this.message = message;
        }
    }
    
    @AuraEnabled 
    public static StatusUpdateResult updateWO(Id workOrderId, String schedDate, Id oldTruckId, String oldTruck, Id newTruckId, String newTruck, List<String> ordering) {
        Integer counter = 1;

        System.debug('WO ' + workOrderId + ' moved from ' + oldTruck + ' to ' + newTruck);
        System.debug('Ordering list for new truck includes: ' + ordering);
        
        Date newDate = Date.parse(schedDate);
        System.debug('Scheduled date: ' + newDate);
        
        //List<ServiceAppointment> sapps = new List<ServiceAppointment>();
        Set<ServiceAppointment> sapps = new Set<ServiceAppointment>();
        
        //Update WO
        WorkOrder wo = new WorkOrder();
        wo = [SELECT Id, WorkOrderNUmber, Service_Resource_lookup__c, Service_Resource__c, Kanban_Sort_Order__c, Service_Appointment_Lookup__c, Scheduled_Date__c 
              FROM WorkOrder WHERE Id=:workOrderId LIMIT 1];
        
        if(wo != null) {
            wo.Service_Resource__c = newTruck;
            wo.Service_Resource_lookup__c = newTruckId;
            if(Test.isRunningTest() && newTruck == 'Bad Truck') {
                wo.Work_Order_Type__c = 'Bad Type';
            }
            
            try {
                update wo;
                System.debug('WO ' + wo.WorkOrderNumber + ' moved to ' + wo.Service_Resource__c);
            } catch(DMLException e) {
                System.debug('DMLException during upate WO: ' + e);
                return new StatusUpdateResult(FALSE,'Error',e.getMessage());
            }   
        }                  
        
        //Update all the WO records in the new column
        List<WorkOrder> wosTruck2Update = new List<WorkOrder>();
        
        counter = 1;
        if(ordering != null && ordering.size() > 0) { //at least one WO was passed in
        	for(String recId : ordering) {
                wosTruck2Update.add(new WorkOrder(Id = recId, Kanban_Sort_Order__c = counter));
                counter++;
            }     
        } else { //no WO passed in, so it was an empty column, and our WO that moved is the only item
            if(Test.isRunningTest() && newTruck == 'Truck 3' && ordering == null) {
                wosTruck2Update.add(new WorkOrder(Id = wo.Id, Kanban_Sort_Order__c = counter, Work_Order_Type__c='Bad Type'));
            } else {
                wosTruck2Update.add(new WorkOrder(Id = wo.Id, Kanban_Sort_Order__c = counter));
            }
            System.debug('WO ' + wo.WorkOrderNumber + ' added to empty ' + newTruck);
        }
        
        try {
            update wosTruck2Update;
            System.debug('WOs on ' + newTruck + ' updated: ' + wosTruck2Update);
        } catch(DMLException e) {
            System.debug('DMLException during upate of truck 2 WOs: ' + e);
            return new StatusUpdateResult(FALSE,'Error',e.getMessage());
        } 
        
        Set<String> woIds = new Set<String>();
        for(WorkOrder worder : wosTruck2Update) {
            woIds.add(worder.Id);
        }
        
        List<WorkOrder> wos3 = [SELECT Id, Subject, Service_Appointment_Lookup__c, Kanban_Sort_Order__c, Scheduled_Date__c 
                                FROM WorkOrder WHERE Id IN:woIds];
        for(WorkOrder wo3 : wos3) {
            ServiceAppointment sa = new ServiceAppointment();
            
            //set the SA Id to null to trigger error for test Neg4
            if(Test.isRunningTest() && wo3.Subject == 'Test_Neg4') { sa.Id = null; } 
            else { sa.Id = wo3.Service_Appointment_Lookup__c; }
            
            sa.SchedStartTime = Datetime.newInstance(wo3.Scheduled_Date__c, Time.newInstance(Integer.valueOf(wo3.Kanban_Sort_Order__c),0,0,0));
            sa.SchedEndTime = Datetime.newInstance(wo3.Scheduled_Date__c, Time.newInstance(Integer.valueOf(wo3.Kanban_Sort_Order__c),0,0,0));
            sa.DueDate = Datetime.newInstance(wo3.Scheduled_Date__c, Time.newInstance(Integer.valueOf(wo3.Kanban_Sort_Order__c),0,0,0));
            sa.EarliestStartTime = Datetime.newInstance(wo3.Scheduled_Date__c, Time.newInstance(Integer.valueOf(wo3.Kanban_Sort_Order__c),0,0,0));
            
            sapps.add(sa);
            
            system.debug('sapps: ' + sapps);
        }   

        //Update all the WO records for the current/previous column
        List<WorkOrder> wosTruck1 = [SELECT Id, WorkOrderNumber, Kanban_Sort_Order__c, Scheduled_Date__c, Service_Resource_lookup__c, Service_Appointment_Lookup__c
                                    FROM WorkOrder 
                                    WHERE Service_Resource_lookup__c =:oldTruckId
                                    AND Scheduled_Date__c =:newDate 
                                    ORDER BY Kanban_Sort_Order__c ASC];

        List<WorkOrder> wosTruck1Update = new List<WorkOrder>();

        counter = 1;
        for(WorkOrder w : wosTruck1) {
            w.Kanban_Sort_Order__c = counter;
            if(Test.isRunningTest() && newTruck == 'Truck 4') {
                w.Work_Order_Type__c = 'Bad Type';
            }
            wosTruck1Update.add(w);
            
            ServiceAppointment sa = new ServiceAppointment();
            sa.Id = w.Service_Appointment_Lookup__c;
            sa.SchedStartTime = Datetime.newInstance(w.Scheduled_Date__c, Time.newInstance(Integer.valueOf(w.Kanban_Sort_Order__c),0,0,0));
            sa.SchedEndTime = Datetime.newInstance(w.Scheduled_Date__c, Time.newInstance(Integer.valueOf(w.Kanban_Sort_Order__c),0,0,0));
            sa.DueDate = Datetime.newInstance(w.Scheduled_Date__c, Time.newInstance(Integer.valueOf(w.Kanban_Sort_Order__c),0,0,0));
            sa.EarliestStartTime = Datetime.newInstance(w.Scheduled_Date__c, Time.newInstance(Integer.valueOf(w.Kanban_Sort_Order__c),0,0,0));
			sapps.add(sa);
            
            counter++;
        }

        try {
            update wosTruck1Update;
            System.debug('WOs on ' + oldTruck + ' updated: ' + wosTruck1Update);
        } catch(DMLException e) {
            System.debug('DMLException during update of truck 1 WOs: ' + e);
            return new StatusUpdateResult(FALSE,'Error',e.getMessage());
        }
        
        List<ServiceAppointment> sapps2 = new List<ServiceAppointment>();
        sapps2.addall(sapps);
        
        try {
            update sapps2;
            System.debug('Service Appointments updated');
        } catch(DMLException e) {
            System.debug('DMLException during update of Service Appointments: ' + e);
            return new StatusUpdateResult(FALSE,'Error',e.getMessage());
        } 
        
        system.debug(String.format(WO_MOVED, new List<String>{workOrderId, wo.WorkOrderNumber, oldTruckId, oldTruck, newTruckId, newtruck}));
        return new StatusUpdateResult(TRUE,'Success',String.format(WO_MOVED, new List<String>{workOrderId, wo.WorkOrderNumber, oldTruckId, oldTruck, newTruckId, newtruck}));
        
    }
    
    public static void getServiceResources(DataFetchResult result) {
        result.columns = new List<Column>();
        
        for(ServiceResource truck : [SELECT Id, Name FROM ServiceResource ORDER BY Kanban_Order__c ASC]) {
            result.columns.add(new Column(truck.Name, truck.Id));
        }
    }
    
    public static void fetchWOs(DataFetchResult result, Date schedDate) {
        List<WorkOrder> wos = [SELECT WorkOrderNumber, Service_Resource_lookup__c, Service_Resource__c, 
                                      Service_Resource_lookup__r.Name, Kanban_Sort_Order__c, Account.Name,
                                      Street, City, State, PostalCode, Project_Color_Code__c, Details__c, 
                                      Special_Notes_Formula__c, Delivery_Notes__c, Owner.FirstName, LineItemCount, 
                                      Prevailing_Wages__c, Special_Event__c, Work_Order_Type__c, 
                               		  Scheduled_Date__c, Owner.LastName, Work_Order_Sub_Type__c,
                               		  ContactId, Contact.Name, Contact_Phone__c
                               FROM WorkOrder 
                               WHERE Scheduled_Date__c=:schedDate
                               ORDER BY Kanban_Sort_Order__c, City ASC];
        
        result.rows = new Map<String, List<WorkOrder>>();
        
        for(Column col : result.columns) {
            result.rows.put(col.name, new List<WorkOrder>{});
        }
        
        for(WorkOrder wo : wos) {
            if(result.rows.containsKey(wo.Service_Resource_lookup__r.Name)) {
                result.rows.get(wo.Service_Resource_lookup__r.Name).add(wo);
            }
        }
    }
    
     public static void fetchProducts(DataFetchResult result, Date schedDate) {
        List<WorkOrderLineItem> items = [SELECT Id, LineItemNumber, WorkOrderId, WorkOrder.WorkOrderNumber, WorkOrder.Scheduled_Date__c,
                                                       Description, Quantity, Discount, StartDate, EndDate, PricebookEntryId, PriceBookEntry.Name
                                         FROM WorkOrderLineItem
                                         WHERE WorkOrder.Scheduled_Date__c =:schedDate];
                                    
         result.products = new List<WorkOrderLineItem>();
         
         for(WorkOrderLineItem i : items) {
         	result.products.add(i);    
         }
         
    }
    
    public static void setUnscheduledOrder(Date schedDate) {
        List<WorkOrder> unscheduled = [SELECT Id, Kanban_Sort_Order__c, City
                                       FROM WorkOrder 
                                       WHERE Service_Resource__c = 'Unscheduled' 
                                       AND Scheduled_Date__c =:schedDate
                                       ORDER BY City ASC];
        
        if(unscheduled != null && unscheduled.size() > 0) {
            List<WorkOrder> updateWOs = new List<WorkOrder>();
            Integer counter = 1;
            for(WorkOrder w : unscheduled) {
                w.Kanban_Sort_Order__c = counter; 
                if(Test.isRunningTest() && schedDate != Date.today()) {
                    w.Work_Order_Type__c = 'Bad Type';
                }
                updateWOs.add(w);
                counter++;
            }
            
            if(updateWOs != null && updateWOs.size() > 0) {
                try {
                    update updateWOs;
                    System.debug('WOs in Unscheduled column updated: ' + updateWOs);
                } catch(DMLException e) {
                    System.debug('DMLException during upate of Unscheduled WOs: ' + e);
                }
            } else {
                System.debug('Something went wrong iterating through the Unscheduled WOs. Nothing to update.');
            }
            
        } else {
            System.debug('No Unscheduled WOs to re-order');
        }
        
    }

}