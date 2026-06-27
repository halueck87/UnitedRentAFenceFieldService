({
    doInit : function(component, event, helper) {
        var schedDate = component.find("schedDate").get("v.value");
        var dateText = '';
        
        if(schedDate == null || schedDate == "") { //first time load, use tomorrow's date
            var tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate()+1);
            component.set("v.tomorrow", (tomorrow.getMonth() + 1) + '/' + tomorrow.getDate() + '/' +  tomorrow.getFullYear());                
            dateText = (tomorrow.getMonth() + 1) + '/' + tomorrow.getDate() + '/' +  tomorrow.getFullYear();
        	component.set("v.title", "Truck Schedule for " + dateText);
       		helper.loadKanban(component,helper,dateText);            
        } else { //use whatever date you found
            var splitDate = schedDate.split("-");            
            if(splitDate[1] != null) {
                dateText = splitDate[1] + '/' + splitDate[2] + '/' + splitDate[0];    
                component.set("v.tomorrow", dateText);
                component.set("v.title", "Truck Schedule for " + dateText);
            } else {
                dateText = schedDate;
                component.set("v.tomorrow", schedDate);
                component.set("v.title", "Truck Schedule for " + schedDate);
            }        
        	helper.loadKanban(component,helper,dateText);            
            component.set("v.refresh", "true");            
        }     
    },    
   
    applySortable : function( component, event, helper ) {   
        var sortableApplied = component.get( "v.sortableApplied" );
        var scriptsLoaded   = component.get( "v.scriptsLoaded" );
        //Apply the jQuery Sortable when the DOM is ready and the Scripts have been loaded. 
        if(scriptsLoaded  && !sortableApplied && jQuery( ".slds-lane" ).length > 0) {
            component.set( "v.sortableApplied", true );
            helper.applySortable(component,helper);
        }
    },

})