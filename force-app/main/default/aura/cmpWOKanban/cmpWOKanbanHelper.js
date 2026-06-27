({  
    loadKanban : function(component, helper, schedDate) {
        component.set( "v.scriptsLoaded", true );        
        helper.showSpinner( component );
        
        var action = component.get("c.initialize");
        action.setParams({"schedDate" : schedDate});

        action.setCallback( this, function( response ) {
            var state = response.getState();
            if ( state === "SUCCESS" ) {
                var result = response.getReturnValue();

                var cols = {};
                result.columns.forEach(
                    function( col ) {
                        cols[col.name] = col; 
                    }
                );
                
                var rows = [];               
                for( var key in result.rows ) {
                    rows.push( { value: result.rows[key], key: cols[key] } );
                }
                
                var products = [];
                for(var key in result.products) {
                    products.push({ value: result.products[key], key: key });
                }
                
                for( var r in rows) {
                    for(var l in rows[r].value) {
                        
                        if(rows[r].value[l].Work_Order_Type__c == 'Delivery / Install') {                            
                            rows[r].value[l].Work_Order_Type__c = 'card_blue';
                        } else if(rows[r].value[l].Work_Order_Type__c == 'Pick Up') {
                            rows[r].value[l].Work_Order_Type__c = 'card_green';
                        } else if(rows[r].value[l].Work_Order_Type__c == 'Service Call') {
                            rows[r].value[l].Work_Order_Type__c = 'card_orange';
                        } else {
                            rows[r].value[l].Work_Order_Type__c = 'card_white';
                        }
                        
                        //push the list of products into the correct WO row
                        rows[r].value[l].products = [];
                        for(var p in products) { //for each product
                            if(products[p].value.WorkOrderId == rows[r].value[l].Id) { //the product is for this WO, so add it
                                rows[r].value[l].products.push(products[p]);
                            }
                        }        
                    }
                    
                }
                
                component.set( "v.columns", result.columns );
                component.set( "v.rows", rows );                
                component.set( "v.products", result.products );    
                component.set( "v.sortableApplied", false );
                
                helper.hideSpinner( component );
                
            }
            else {
                var errors = response.getError();                
                /*helper.showToast( 
                    {
                        "title"     : "Error", 
                        "message"   : "Error: " + JSON.stringify( errors[0].message ) + ", State: " + state, 
                        "isSuccess" : "error"
                    } 
                );*/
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
    
    applySortable : function(component,helper) {     
        
        jQuery(".slds-lane").sortable(
            {
                revert              : false,
                connectWith         : ".slds-lane",
                handle              : ".slds-tile",
                placeholder         : "slds-item-placeholder",
                cursor 				: "grabbing",
                scroll				: true,
                scrollSensitivity	: 50,
                scrollSpeed			: 50,
                tolerance			: "pointer",
                containment			: "document"
            }
        );
        
        jQuery(".slds-lane").on(
            "sortstart",
            $A.getCallback(
                function(event, ui) {       
                    jQuery(ui.item).addClass("moving");
                }
            )
        );
        
        jQuery(".slds-lane").on(
            "sortstop",
            $A.getCallback(
                function( event, ui ) {                    
                    jQuery(ui.item).removeClass("moving");

                    var woId              = $( ui.item ).data( "id" );
                    var schedDate		  = component.get("v.tomorrow");
                    var oldTruckId        = $( ui.item ).data( "truckid" );
                    var oldTruck          = $( ui.item ).data( "truck" );
                    var newTruckId        = $( ui.item ).parents().data( "truckid" );
                    var newTruck          = $( ui.item ).parents().data( "truck" );
                    var ordering = [];
                    
                    helper.showSpinner(component);
                    
                    var action = component.get("c.updateWO");
                    var params = {
                        "workOrderId" : woId,
                        "schedDate"	: schedDate,
                        "oldTruckId" : oldTruckId,
                        "oldTruck" : oldTruck,
                        "newTruckId" : newTruckId,
                        "newTruck" : newTruck,
                        "ordering" : []
                    };
                    
                    $( ui.item ).data("truck",newTruck);
                    $( ui.item ).data("truckid",newTruckId);
                    
                    //Maintain the ordering within the lane.
                    $( ui.item ).parent().children().each(
                        function() {
                            if($(this).data("id") != null) {
                                params.ordering.push( $(this).data("id"));
                            }
                        }
                    );

                    action.setParams(params);
                        
                    action.setCallback( 
                        helper,
                        function( response ) {
                            var state = response.getState();
                            
                            helper.hideSpinner(component);
                            
                            if( state === "SUCCESS" ) {                                    
                                var updateStatus = response.getReturnValue();                                
                                //helper.showToast(updateStatus);
                            }
                        }
                    );
                    $A.enqueueAction(action);
                }
            )
        );
    },

})