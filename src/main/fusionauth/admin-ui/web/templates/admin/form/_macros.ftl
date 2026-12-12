[#ftl/]
[#-- @ftlvariable name="form" type="io.fusionauth.domain.form.Form" --]
[#-- @ftlvariable name="fields" type="java.util.Map<java.util.UUID, io.fusionauth.domain.form.FormField>" --]
[#-- @ftlvariable name="formTypes" type="io.fusionauth.domain.form.FormType[]" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as formContent/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]

[#macro formFields action verifyEmailIncluded verifyPhoneIncluded]
  [@formContent.inputFieldSet]
    [#if action=="add"]
      [@control.text name="formId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}id')/]
    [#else]
      [@control.text name="formId" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}readOnly')/]
    [/#if]
    [@control.text name="form.name" autocapitalize="on" autocomplete="on" autocorrect="on" autofocus="autofocus" required=true tooltip=function.message('{tooltip}displayOnly')/]
    [@control.hidden id="form_type_hidden" name="form.type"/]
    [@control.select name="form.type" items=formTypes tooltip=function.message('{tooltip}readOnly') disabled=true/]
  [/@formContent.inputFieldSet]

  <fieldset class="form-row mt-8 min-w-0">
    <legend id="form-step-table-label" class="text-lg font-semibold leading-6 text-slate-900 border-b border-slate-200 w-full pb-4"
      data-registration-label="${message.inline("steps")}"
      data-admin-registration-label="${message.inline("sections")}"
      data-admin-user-label="${message.inline("sections")}"
      data-self-service-user-label="${message.inline("sections")}"
      data-registration-step-label="${message.inline("step")}"
      data-admin-registration-step-label="${message.inline("section")}"
      data-admin-user-step-label="${message.inline("section")}"
      data-self-service-user-step-label="${message.inline("section")}"
      data-admin-registration-error="${message.inline("no-sections")}"
      data-admin-user-error="${message.inline("no-sections")}"
      data-registration-error="${message.inline("no-steps")}"
      data-self-service-user-error="${message.inline("no-sections")}">
      [@message.print "steps"/]
    </legend>

    [#if fieldMessages["form.steps"]?has_content || fieldMessages["form.steps.fields"]?has_content]
      <div class="mt-4 border-b border-slate-200 pb-4">
        [#if fieldMessages["form.steps"]?has_content]
          [#list fieldMessages["form.steps"] as e]
            [@message.alert type="error" message=e.message includeDismissButton=false/]
          [/#list]
        [/#if]
        [#if fieldMessages["form.steps.fields"]?has_content]
          [#list fieldMessages["form.steps.fields"] as e]
            [@message.alert type="error" message=e.message includeDismissButton=false/]
          [/#list]
        [/#if]
      </div>
    [/#if]

    <div class="flex overflow-x-scroll">
    <table id="form-step-table" class="mt-4 listing w-full divide-y divide-slate-300" data-template="form-step-row-template" data-delete-button=".step-delete">
      <thead></thead>
      [@formContent.tableBody]
        [@formContent.tableRow class="empty-row"]
          [@formContent.dataCell colspan=1][@message.print key="no-steps"/][/@formContent.dataCell]
        [/@formContent.tableRow]
        [#-- Form Steps --]
       [#list form.steps as step]
        <tr class="step-row">
          <td class="form-row top px-2 text-sm whitespace-normal text-slate-700 ">
            <div class="w-full flex justify-between mt-6 mb-5">
              <div class="flex gap-1 text-lg font-medium text-slate-900 items-center">
                <span class="form-row-step-label">[@message.print key="step"/]</span>
                <span class="form-row-step-index">${(step?index) + 1}</span>:
                [#if step.type == "collectData"]
                  [@message.print key="step-form-fields"/]
                  [@wrappers.tooltipIcon id="create-form-fields" tooltipKey="{tooltip}create-form-fields" /]
                [#elseif step.type == "verifyEmail"]
                  [@message.print key="create-email-verification"/]
                  [@wrappers.tooltipIcon id="create-email-verification" tooltipKey="{tooltip}create-email-verification" /]
                [#else]
                  [@message.print key="create-phone-verification"/]
                  [@wrappers.tooltipIcon id="create-phone-verification" tooltipKey="{tooltip}create-phone-verification" /]
                [/#if]
              </div>
              [@button.linkWithText href="#" textKey="delete" class="step-delete" style="warning" size="sm"/]
            </div>
            <div class="d-inline-block">
              <div class="flex items-start">

               <div class="re-orderable flex w-14 h-7 rounded-md  mr-8 mt-2">
                [@button.upDownButton idx="step-${step?index}" /]
               </div>

              [#-- step types don't need the generated id from [@control.hidden]. It will get stale while we
               move things around anyways, and could be misleading. --]
              <input type="hidden" name="form.steps[${step?index}].type" value="${step.type}"/>

              [#-- collectData input is different from verify steps --]
              [#if step.type == "collectData"]
                <table class="listing w-full divide-y divide-slate-300" data-template="form-field-row-template" data-delete-button=".field-delete">
                   <thead class="bg-slate-100">
                     <tr>
                       <th class="tight group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon rounded-t"></th>
                       <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="name"/]</th>
                       <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="key"/]</th>
                       <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="control"/]</th>
                       <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="type"/]</th>
                       <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="required"/]</th>
                       <th class="action px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase action sortable rounded-t">[@message.print key="action"/]</th>
                     </tr>
                   </thead>
                   <tbody class="divide-y divide-slate-200">
                     <tr class="empty-row">
                       <td colspan="6">[@message.print key="no-fields"/]</td>
                     </tr>
                     [#list (step.fields)![] as fieldId]
                     <tr class="field-row border-b border-slate-300 first:border-t-0 last:border-b-0 hover:bg-slate-50">
                       [@control.hidden name="form.steps[${step?index}].fields[${fieldId?index}]" /]
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">
                         <div class="re-orderable flex w-14 h-7 rounded-md ">
                           [@button.upDownButton idx="field-${fieldId?index}" /]
                         </div>
                       </td>
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">${properties.display(fields(fieldId), "name")}</td>
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">${properties.display(fields(fieldId), "key")}</td>
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">${properties.display(fields(fieldId), "control")}</td>
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">${properties.display(fields(fieldId), "type")}</td>
                       <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">${properties.displayBoolean(fields(fieldId), "required", false)}</td>
                       <td class="action px-2 py-4 text-sm whitespace-normal text-slate-700">
                          [@button.linkWithText href="#" textKey="delete" class="field-delete" style="warning" size="sm"/]
                       </td>
                     </tr>
                     [/#list]
                   </tbody>
                </table>
              </div> [#-- of flex items start  --]
              <div class="my-6 ml-[72px]">
                [@button.iconLinkWithText href="/ajax/form/field/add" textKey="add-field" data_add_button="" size="md"/]
              </div>
              [#else]
                [#-- since we don't have a full table, pad the bottom to avoid being too close to the Add Step button --]
                <div class="pb-13"></div>
              [/#if]
            </div> [#-- of d-inline-block --]
         </td>
        </tr>
        [/#list]
      [/@formContent.tableBody]
    </table>
    </div>

      [#-- Step Template --]
      <script type="text/x-template" id="form-step-row-template">
       <tr class="step-row">
       <td class="form-row top px-2 text-sm whitespace-normal text-slate-700 ">
            <div class="w-full flex justify-between mt-6 mb-5">
              <div class="flex gap-1 text-lg font-medium text-slate-900 items-center">
                <span class="form-row-step-label">derived</span>
                <span class="form-row-step-index">derived</span>:
                {{#if isVerificationStep}}
                  {{#if isEmailVerificationStep}}
                    [@message.print key="create-email-verification"/]
                    [@wrappers.tooltipIcon id="create-email-verification" tooltipKey="{tooltip}create-email-verification" /]
                  {{else}}
                    [@message.print key="create-phone-verification"/]
                    [@wrappers.tooltipIcon id="create-phone-verification" tooltipKey="{tooltip}create-phone-verification" /]
                  {{/if}}
                {{else}}
                  [@message.print key="step-form-fields"/]
                  [@wrappers.tooltipIcon id="create-form-fields" tooltipKey="{tooltip}create-form-fields" /]
                {{/if}}
              </div>
              [@button.linkWithText href="#" textKey="delete" class="step-delete" style="warning" size="sm"/]
            </div>
         <div class="d-inline-block">
           <div class="flex items-start">
             <div class="re-orderable flex w-14 h-7 rounded-md mr-8 mt-2">
               [@button.upDownButton idx="step-{{stepIndex}}" /]
             </div>

             {{#if isVerificationStep}}
               {{#if isEmailVerificationStep}}
                 <input type="hidden" name="form.steps[{{stepIndex}}].type" value="verifyEmail"/>
               {{else}}
                 <input type="hidden" name="form.steps[{{stepIndex}}].type" value="verifyPhoneNumber"/>
               {{/if}}
               <div class="pb-13"></div>
             {{else}}
                <input type="hidden" name="form.steps[{{stepIndex}}].type" value="collectData"/>
                <table class="listing w-full divide-y divide-slate-300" data-template="form-field-row-template" data-delete-button=".field-delete">
                  <thead class="bg-slate-100">
                   <tr>
                     <th class="tight group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon rounded-t"></th>
                     <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="name"/]</th>
                     <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="key"/]</th>
                     <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="control"/]</th>
                     <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="type"/]</th>
                     <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon">[@message.print key="required"/]</th>
                     <th class="action px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase action sortable rounded-t">[@message.print key="action"/]</th>
                   </tr>
                  </thead>
                  <tbody class="divide-y divide-slate-200"> </tbody>
                </table>
                </div>
                <div class="my-6 ml-[72px]">
                  [@button.iconLinkWithText href="/ajax/form/field/add" textKey="add-field" data_add_button="" size="md"/]
                </div>
               {{/if}}
         </div>
       </td>
       </tr>
      </script>
      [#-- Form Field Template --]
      <script type="text/x-template" id="form-field-row-template">
       <tr class="field-row border-b border-slate-300 first:border-t-0 last:border-b-0 hover:bg-slate-50">
         <input type="hidden" name="form.steps[{{step}}].fields[{{index}}]" value="{{fieldId}}" />
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">
           <div class="re-orderable flex w-14 h-7 rounded-md">
             [@button.upDownButton idx="new-row{{index}}" /]
           </div>
         </td>
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">{{fieldName}}</td>
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">{{fieldKey}}</td>
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">{{cap fieldControl}}</td>
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">{{cap fieldType}}</td>
         <td class="px-2 py-4 text-sm whitespace-normal text-slate-700">{{yesNo required}}</td>
         <td class="action px-2 py-4 text-sm whitespace-normal text-slate-700">
           [@button.linkWithText href="#" textKey="delete" style="warning" class="field-delete" size="sm"/]
         </td>
       </tr>
      </script>
      <div id="registration-add-step-div" class="mt-6">
        [@button.actionMenu title="Add Step" ]
          [@button.actionMenuItem href="#" icon="edit" textKey="create-form-fields" id="form-add-fields-button"/]
          [@button.actionMenuItem href="#" icon="edit" disabled=verifyEmailIncluded textKey="create-email-verification" id="form-add-email-verification-step-button"/]
          [@button.actionMenuItem href="#" icon="edit" disabled=verifyPhoneIncluded textKey="create-phone-verification" id="form-add-phone-verification-step-button"/]
        [/@button.actionMenu]
      </div>
       <div id="non-registration-add-section-div" class="mt-6">
         [@button.iconLinkWithText href="#" textKey="add-section" id="form-section-add-button" /]
       </div>
  </fieldset>
[/#macro]
