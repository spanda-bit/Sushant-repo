import getSubCategories from '@salesforce/apex/KnowledgeCommunityHelper.getAllSubcategoryData';
import { CurrentPageReference } from 'lightning/navigation';
import getLabel from '@salesforce/apex/KnowledgeCommunityHelper.getDataCategoriesLabel';
import { LightningElement,track, wire, api} from 'lwc';
// import standard toast event 
//import {ShowToastEvent} from 'lightning/platformShowToastEvent'
export default class knowledgeCommunitySideMenu extends LightningElement {
 
    @track wrapped_records
    @api currentcat;
    @api
    getSubItems(item){
        getSubCategories({topCategory:this.currentCat}).then(response=>{
         
            return response;
        })
    }
   
    connectedCallback(){
      
        if(this.currentcat==undefined){
           
            this.wrapped_records = ['Internal', 'External'];
        }
        else{
          
            getSubCategories({topCategory:this.currentcat}).then(response=>{
                this.wrapped_records=response;
            })
        }
    }

    handleSelection(event){
        this.currentCat=event.detail.message;

        this.connectedCallback();
    }
    itemClick(event){
       
        this.connectedCallback();
    }

}