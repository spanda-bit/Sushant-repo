import { LightningElement, api } from 'lwc';

import getSubCategories from '@salesforce/apex/KnowledgeCommunityHelper.getAllSubcategoryNames';
import getDescription from '@salesforce/apex/KnowledgeCommunityHelper.getKnowledgeCategoryDescription';
import getLabel from '@salesforce/apex/KnowledgeCommunityHelper.getDataCategoriesLabel';
export default class KnowledgeCategoryVisualizer extends LightningElement {
  @api categoryname;
  @api displayfooter;
  displayName;
  description;
  
  connectedCallback(){
    getDescription({categoryname:this.categoryname}).then(response=>{
      this.description=response;
     
  });
    getLabel({theName:this.categoryname}).then(response=>{
      this.displayName=response;
    });

  }
  handleClick(){
    const event = new CustomEvent('rerender', {bubbles:true , composed:true, detail:{message:this.categoryname,displayName:this.displayName}});
    this.dispatchEvent(event);
  }
}