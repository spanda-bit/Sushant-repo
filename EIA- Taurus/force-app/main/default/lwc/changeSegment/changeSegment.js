import { LightningElement, api } from 'lwc';
import segmentTitle from "@salesforce/label/c.Account_Segment_title";
export default class ChangeSegment extends LightningElement {
   label ={segmentTitle};
   @api recordId;
  // flowApiName="Calculate_Additional_Segment_Points";
  renderFlow=false;
  get flowInputVaraibles(){
    return [
{
         name: "recordId",
         type: "String",
         value:this.recordId
    }
    ]
  }
  handleFlowStatusChange(event){
     console.log('status ',event.detail.status);
     if(event.detail.status=='FINISHED'){
        window.location.reload();
     }
  }

   handleClick(){
    this.renderFlow=true;
   }
  
}