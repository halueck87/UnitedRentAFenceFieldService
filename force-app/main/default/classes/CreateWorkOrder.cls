public with sharing class CreateWorkOrder {
    @InvocableMethod
    public static void createWorkOrder(List<String> opptyIds) {
        //get the Opportunity so we can access Account Id 
        Opportunity opp = [SELECT Name, AccountId, Account.Name, Pricebook2Id, Scheduled_Date__c, Prevailing_Wages_Check__c, 
                           Special_Event__c, Delivery_Notes__c, Install_Street_Line_1__c, Install_Street_Line_2__c, 
                           Install_City__c, Install_State__c, Install_Zip__c, OwnerId, StageName, Service_Call_Date__c, 
                           Pickup_Date__c, Service_Call_Notes__c, Pickup_Notes__c, Key_Contact__c, Key_Contact__r.Phone
                           FROM Opportunity WHERE Id=:opptyIds[0] LIMIT 1];
        
        // Resolve the Pricebook ID — fall back to Standard Pricebook if Opp has none
        Id pricebookId = opp.Pricebook2Id != null 
            ? opp.Pricebook2Id 
            : [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
        
        //set up Work Order
        WorkOrder wo = new WorkOrder();
        wo.Parent_Opportunity__c = opp.Id;
        wo.AccountId = opp.AccountId; //tie it to the Account
        wo.ContactId = opp.Key_Contact__c; //tie it to the Contact
        wo.Contact_Phone__c = opp.Key_Contact__r.Phone;
        wo.Pricebook2Id = pricebookId; //tie it to the resolved Price Book
        wo.OwnerId = opp.OwnerId; //tie to Owner of Oppty
        wo.Service_Resource__c = 'Unscheduled';
        wo.ServiceTerritoryId = Label.Default_Service_Territory; 
        wo.Subject = opp.Name;
        //Address
        wo.Street = opp.Install_Street_Line_1__c;
        if(String.isNotBlank(opp.Install_Street_Line_2__c)) {wo.Street += ' ' + opp.Install_Street_Line_2__c;}
        wo.City = opp.Install_City__c;
        wo.State = opp.Install_State__c;
        wo.PostalCode = opp.Install_Zip__c;
        //Other deets
        wo.Prevailing_Wages__c = opp.Prevailing_Wages_Check__c;
        wo.Special_Event__c = opp.Special_Event__c;
        
        // Set Work Order Type, Delivery Notes, and scheduled date in a single block
        Date scheduledDate = null;
        if(opp.StageName == 'Delivery Scheduled') {
            wo.Work_Order_Type__c = 'Delivery / Install';
            wo.Delivery_Notes__c  = opp.Delivery_Notes__c;
            scheduledDate         = opp.Scheduled_Date__c;
        } else if(opp.StageName == 'Partial Pick-Up' || opp.StageName == 'Full Pick-Up') {
            wo.Work_Order_Type__c = 'Pick Up';
            wo.Delivery_Notes__c  = opp.Pickup_Notes__c;
            scheduledDate         = opp.Pickup_Date__c;
        } else { //default to: opp.StageName == 'Service Call Scheduled'
            wo.Work_Order_Type__c = 'Service Call';
            wo.Delivery_Notes__c  = opp.Service_Call_Notes__c;
            scheduledDate         = opp.Service_Call_Date__c;
        }

        // Set StartDate (8am) and EndDate (10am) as placeholders —
        // these will be updated when scheduling is finalized in the Scheduling Console
        if(scheduledDate != null) {
            wo.StartDate = Datetime.newInstance(scheduledDate, Time.newInstance(8, 0, 0, 0));
            wo.EndDate   = Datetime.newInstance(scheduledDate, Time.newInstance(10, 0, 0, 0));
        } else {
            wo.StartDate = Datetime.now();
            wo.EndDate   = Datetime.now().addHours(2);
        }
        
        wo.Kanban_Sort_Order__c = 1;
        
        //create the WO
        insert wo;

        // Create Service Appointment directly so we control the field values
        // EarliestStartTime and DueDate are set from WO StartDate (8am on scheduled date)
        // SchedStartTime and SchedEndTime are intentionally left blank —
        // the Scheduling Console will set these when the job is dispatched
        ServiceAppointment sa = new ServiceAppointment();
        sa.ParentRecordId     = wo.Id;
        sa.EarliestStartTime  = wo.StartDate;
        sa.DueDate            = wo.StartDate;
        sa.Street             = wo.Street;
        sa.City               = wo.City;
        sa.State              = wo.State;
        sa.PostalCode         = wo.PostalCode;
        sa.ServiceTerritoryId = Label.Default_Service_Territory;
        sa.Status             = 'None';
        insert sa;

        // Store the SA Id back on the Work Order for easy lookup
        wo.Service_Appointment_Lookup__c = sa.Id;
        
        //set up WO Line Items list
        List<WorkOrderLineItem> woitems = new List<WorkOrderLineItem>();
        
        //get Products on Oppty 
        List<OpportunityLineItem> products = [SELECT Product2Id, OpportunityId, ProductCode, Description, Job_Type__c, Discount, Units_Picked_Up__c, 
                                                Sum_of_Units_Picked_Up__c, Pickup_Quantity__c, Quantity, Measurement__c, Unit_Conversion_On_Site__c, 
                                                Unit_Conversion_Pickup__c, Unit_Conversion_Order__c, Total_On_Site__c, ServiceDate, UnitPrice, TotalPrice, 
                                                Subtotal, ListPrice FROM OpportunityLineItem WHERE OpportunityId=:opp.Id];
        
        String lineitems = '';
        //for each Product, create a new WO Line Item tied to WO
        for(OpportunityLineItem product : products) {
            WorkOrderLineItem woitem = new WorkOrderLineItem();
            woitem.WorkOrderId  = wo.Id; //tie it to the WO
            woitem.Description  = product.Description;
            woitem.Quantity     = product.Quantity;
            woitem.Discount     = product.Discount;
            woitem.StartDate    = Date.today(); 
            woitem.EndDate      = Date.today() + 7; 
                        
            // Use the resolved pricebookId (consistent with the WO) to find the PricebookEntry
            PricebookEntry pbentry = [SELECT Pricebook2Id, Product2.Id, Product2.Name 
                                      FROM PricebookEntry 
                                      WHERE Product2Id = :product.Product2Id 
                                      AND Pricebook2Id = :pricebookId 
                                      LIMIT 1];
            woitem.PricebookEntryId = pbentry.Id;
            
            woitems.add(woitem); //add the WO Line Item to the list to be inserted
            
            //build a string of just the WO Item's product Name and Quantity
            lineitems += '(' + woitem.Quantity.intValue() + ') ' + pbentry.Product2.Name + '\n';
        }
        
        //create the WO Line Items for the WO in bulk 
        insert woitems;

        // Final WO update — stores SA lookup and any other fields set after insert
        update wo;
    }
}