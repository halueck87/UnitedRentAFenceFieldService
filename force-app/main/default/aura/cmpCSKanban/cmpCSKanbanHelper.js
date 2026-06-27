({
    setUpRefresh : function(component, event, helper) { 
        var minutes = component.get("v.minutes");
        //formula: (1*60*1000)
        //1 min = 60 seconds = 60,000 milliseconds 
        //10 min = 600 seconds = 600,000 milliseconds
        //60 min = 3,600 seconds = 3,600,000 milliseconds
        var milliseconds = minutes*60*1000;
        
        console.log('milliseconds: ' + milliseconds);
        
        var i = 0;
        var interval = window.setInterval(
    						$A.getCallback(function() {
                                var value = i++;
                                console.log('Refresh started - ' + value + ' from component Id ' + component.getGlobalId());
                                helper.determineDate(component,event,helper);
                                component.set("v.counter", value);
                                console.log('Refresh finished');
                            }), milliseconds
		);
        component.set("v.setIntervalId", interval);
    },
    
    determineDate : function(component, event, helper) { 
        var schedDate = component.find("schedDate").get("v.value");
        var dateText = '';
        
        if(schedDate == null || schedDate == "") { //first time load, use today's date
            var today = new Date();
            component.set("v.today", (today.getMonth() + 1) + '/' + today.getDate() + '/' +  today.getFullYear());                
            dateText = (today.getMonth() + 1) + '/' + today.getDate() + '/' +  today.getFullYear();
            if(dateText.startsWith("0")) { dateText = dateText.substring(2,20); } 
        } else { //use whatever date you found
            if(schedDate.includes("-")) {
                //console.log('User entered a new date in YYYY-MM-DD format');
                var splitDate = schedDate.split("-"); 
                dateText = splitDate[1] + '/' + splitDate[2] + '/' + splitDate[0];   
                if(dateText.startsWith("0")) { dateText = dateText.substring(1,20); }
            } else {
                //console.log('Page is refreshing a current date in format MM/DD/YYYY');
                dateText = schedDate;
            }        
            component.set("v.today", dateText);
            component.set("v.refresh", "true");            
        }
        component.set("v.title", "Schedule for Week Starting " + dateText);
        helper.loadKanban(component, helper, dateText);
    },
    
    loadKanban : function(component, helper, schedDate) {
        helper.showSpinner( component );
        
        var action = component.get( "c.initialize" );
        action.setParams({
            "schedDate" : schedDate
        });

        action.setCallback( this, function( response ) {
            var state = response.getState();
            if ( state === "SUCCESS" ) {
                var result = response.getReturnValue();  
                
                var products = [];
                for(var key in result.products) {
                    products.push({ value: result.products[key], key: key });
                }
                
                var cols = {};
                result.columns.forEach(
                    function( col ) {
                        var colDate = new Date(col.name);
                        switch(colDate.getDay()) {
                            case 0:
                                col.name = 'Sun ' + col.name;
                                break;
                            case 1:
                                col.name = 'Mon ' + col.name;
                                break;
                            case 2:
                                col.name = 'Tue ' + col.name;
                                break;
                            case 3:
                                col.name = 'Wed ' + col.name;
                                break;
                            case 4:
                                col.name = 'Thu ' + col.name;
                                break;
                            case 5:
                                col.name = 'Fri ' + col.name;
                                break;
                            case 6:
                                col.name = 'Sat ' + col.name;
                                break;
                        }
                        
                        cols[col.name] = col; 
                        
                        for(var w in col.workorders) {
                            if(col.workorders[w].Work_Order_Type__c == 'Delivery / Install') {                            
                                col.workorders[w].Work_Order_Type__c = 'card_blue';
                            } else if(col.workorders[w].Work_Order_Type__c == 'Pick Up') {
                                col.workorders[w].Work_Order_Type__c = 'card_green';
                            } else if(col.workorders[w].Work_Order_Type__c == 'Service Call') {
                                col.workorders[w].Work_Order_Type__c = 'card_orange';
                            } else {
                                col.workorders[w].Work_Order_Type__c = 'card_white';
                            }
                            //push the list of products into the correct WO row
                            col.workorders[w].products = [];
                            for(var p in products) { //for each product
                                if(products[p].value.WorkOrderId == col.workorders[w].Id) { //the product is for this WO, so add it
                                    col.workorders[w].products.push(products[p]);
                                }
                            }
                        }
                    }
                );

                component.set( "v.columns", result.columns );
                component.set( "v.products", result.products );   
                
                helper.hideSpinner( component );
                
            }
            else {
                var errors = response.getError();
                console.log(errors);
                
                window.clearInterval(component.get("v.setIntervalId"));
				helper.hideSpinner( component );
                
                helper.showToast( 
                    {
                        "title"     : "Error", 
                        "message"   : "Error: " + JSON.stringify( errors[0].message ) + ", State: " + state, 
                        "isSuccess" : "error"
                    } 
                );
            }
        } );
        
        $A.enqueueAction( action );
    },
    
    hideSpinner : function( component ) {
        var eleSpinner = component.find( "spinner" );        
        $A.util.addClass( eleSpinner, "slds-hide" );
    },
    
    showSpinner : function( component ) {
        var eleSpinner = component.find( "spinner" );        
        $A.util.removeClass( eleSpinner, "slds-hide" );
    },
    
    showToast : function( data ) {
        var toastEvent = $A.get( "e.force:showToast" );                                
        toastEvent.setParams(
            {
                duration    : 2000,
                title       : data.title,
                message     : data.message,
                type        : data.type ? data.type : (data.isSuccess ? "success" : "error")
            }
        );        
        toastEvent.fire();
    },
    
    
})