({
	loadList : function(component, truckId, schedDate) {
        var helper = this;   
		var action = component.get( "c.initialize" );
        
        action.setParams({
            "truckId" : truckId,
            "schedDate" : schedDate
        });

        action.setCallback( this, function( response ) {
            var state = response.getState();
            if ( state === "SUCCESS" ) {
                var result = response.getReturnValue();
                
                //console.log(result.truck);
                component.set('v.truck', result.truck);
                
                component.set("v.title", component.get("v.truck") + " Schedule for " + schedDate);
                
                //console.log(result.workorders);
                var wos = {};
                result.workorders.forEach(
                    function( wo ) {
                        wos[wo.Id] = wo; 
                    }
                );
                //console.log(wos);
                
                //console.log(result.items);
                var woitems = [];               
                for( var key in result.items ) {
                    woitems.push( { value: result.items[key], key: wos[key] } );
                }
                //console.log(woitems);
                
                component.set( "v.woitems", woitems );                
                component.set( "v.worders", result.workorders );
                
            }
            else {
                var errors = response.getError();
                this.showToast( 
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
    }
})