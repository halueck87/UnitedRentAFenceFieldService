public class CSKanbanController {
    
    public class Column {
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public List<WorkOrder> workorders {get;set;}
        
        public Column(String Name, String Id, List<WorkOrder> WorkOrders) {
            this.name = Name;
            this.id = Id;
            this.workorders = WorkOrders;
        }
    }
    
    @AuraEnabled
    public static DataFetchResult initialize(String schedDate) {
        DataFetchResult result = new DataFetchResult(); 
        getColumns(result, schedDate);
        getWorkOrders(result, schedDate);
        getProducts(result, schedDate);
        return result;
    }
    
     public class DataFetchResult {
        @AuraEnabled public List<Column> columns {get;set;}
        @AuraEnabled public List<WorkOrderLineItem> products {get;set;}
    }
    
    public static void getColumns(DataFetchResult result, String startDate) {
        result.columns = new List<Column>();
        
        Date input = Date.parse(startDate);
        String nextDate = startDate;
        
        Integer count = 0;
        do {
            result.columns.add(new Column(nextDate, nextDate, null));
            input = input + 1; 
            nextDate = input.format();
            count ++;
        } while (count < 7);
        
    }
    
    public static void getWorkOrders(DataFetchResult result, String startDate) {
        Date input = Date.parse(startDate);
        String nextDate = startDate;
        Date lastDate = input + 6;
        
        List<WorkOrder> wos = [SELECT WorkOrderNumber, Service_Resource_lookup__c, Service_Resource__c, 
                                      Service_Resource_lookup__r.Name, Kanban_Sort_Order__c, Account.Name,
                                      Street, City, State, PostalCode, Project_Color_Code__c, Details__c, 
                                      Special_Notes_Formula__c, Delivery_Notes__c, Owner.FirstName, LineItemCount, 
                                      Prevailing_Wages__c, Special_Event__c, Work_Order_Type__c, 
                               		  Scheduled_Date__c, Owner.LastName, Work_Order_Sub_Type__c,
                               		  ContactId, Contact.Name, Contact_Phone__c
                               FROM WorkOrder 
                               WHERE Scheduled_Date__c >=:Date.parse(startDate)
                               AND Scheduled_Date__c <=:lastDate
                               ORDER BY Kanban_Sort_Order__c ASC];
        
        for(Column col : result.columns) {
            List<WorkOrder> wolist2 = new List<WorkOrder>();
            
            for(WorkOrder wo : wos) {
                if(wo.Scheduled_Date__c == Date.parse(col.id)) {
                    wolist2.add(wo);
                }                    
            }
            
            col.workorders = wolist2;            
        }        
    }
    
    public static void getProducts(DataFetchResult result, String startDate) {
		result.products = new List<WorkOrderLineItem>();
        Date input = Date.parse(startDate);
        Date lastDate = input + 6;
        
        List<WorkOrderLineItem> items = [SELECT Id, LineItemNumber, WorkOrderId, WorkOrder.WorkOrderNumber, WorkOrder.Scheduled_Date__c,
                                                       Description, Quantity, Discount, StartDate, EndDate, PricebookEntryId, PriceBookEntry.Name
                                         FROM WorkOrderLineItem
                                         WHERE WorkOrder.Scheduled_Date__c >=:input
                               			 AND WorkOrder.Scheduled_Date__c <=:lastDate];
         for(WorkOrderLineItem i : items) {
         	result.products.add(i);    
         }
         
    }
    
}