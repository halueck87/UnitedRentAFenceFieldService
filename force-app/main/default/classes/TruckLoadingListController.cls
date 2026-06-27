public class TruckLoadingListController {
    
    @AuraEnabled
    public static DataFetchResult initialize(String truckId, String schedDate) {
        Date input = Date.parse(schedDate);
        
        DataFetchResult result = new DataFetchResult();     
        getTruckName(result, truckId);
        getWorkOrders(result, truckId, input);
        getWorkOrderLineItems(result, truckId, input);
        return result;
    }

    public class DataFetchResult {
        @AuraEnabled public String truck {get;set;}
        @AuraEnabled public List<WorkOrder> workorders {get;set;}        
        @AuraEnabled public Map<String, List<WorkOrderLineItem>> items {get;set;}
    }
    
    static void getTruckName(DataFetchResult result, String truckId) {
        List<ServiceResource> trucks = [SELECT Name FROM ServiceResource WHERE Id=:truckId LIMIT 1];
        for(ServiceResource t : trucks) {
        	result.truck = t.Name; 
        }
    }
        
    static void getWorkOrders(DataFetchResult result, String truckId, Date schedDate) {
        result.workorders = new List<WorkOrder>();        
        for(WorkOrder wo : [SELECT Id, WorkOrderNumber, Kanban_Sort_Order__c, Account.Name, Work_Order_Type__c, Work_Order_Sub_Type__c,
                            Street, City, State, PostalCode, Service_Resource__c, Project_Color_Code__c, Delivery_Notes__c,
                            ContactId, Contact.Name, Contact_Phone__c
                            FROM WorkOrder
                            WHERE Scheduled_Date__c =:schedDate 
                            AND Service_Resource_lookup__c=:truckId
                            ORDER BY Kanban_Sort_Order__c ASC]) {
            result.workorders.add(wo);
        }
    }
    
    static void getWorkOrderLineItems(DataFetchResult result, String truckId, Date schedDate) {
        List<WorkOrderLineItem> woitems = [SELECT Id, LineItemNumber, WorkOrderId, WorkOrder.WorkOrderNumber, WorkOrder.Scheduled_Date__c, 
                                               		Description, Quantity, Discount, StartDate, EndDate, PricebookEntryId, PriceBookEntry.Name
                   						   FROM WorkOrderLineItem 
                                           WHERE WorkOrder.Scheduled_Date__c =:schedDate
                                           AND WorkOrder.Service_Resource_lookup__c=:truckId];
        
        result.items = new Map<String, List<WorkOrderLineItem>>();
        for(WorkOrder wo : result.workorders) {
            result.items.put(wo.id, new List<WorkOrderLineItem>{});
        }
        
        for(WorkOrderLineItem i : woitems) {
            if(result.items.containsKey(i.WorkOrderId)) {
                result.items.get(i.WorkOrderId).add(i);
            }
        }
    }
    
}