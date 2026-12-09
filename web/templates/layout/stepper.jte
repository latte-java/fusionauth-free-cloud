@import java.util.List
@param int step

<%-- The steps from registration to a running instance. Steps before the given one are shown as finished. FusionAuth's
     registration page shows the same steps with the first one active. data-step and data-state say which step an
     item is and how far along it is, for scripts and tests. --%>
!{List<String> keys = List.of("account", "cloud-id", "instance");}
!{List<String> labels = List.of("Account", "Cloud id", "Instance");}
!{String dot = "border-2 flex items-center justify-center relative rounded-full size-6 z-1";}
!{String item = "flex flex-1 flex-col font-semibold gap-2 items-center relative text-xs tracking-wider uppercase";}
!{String line = "before:absolute before:h-[2px] before:right-1/2 before:top-[calc(0.75rem-1px)] before:w-full";}
<ol class="flex mb-10" aria-label="Registration progress">
  @for(int i = 1; i <= labels.size(); i++)
    <%-- The line into a step is orange once the step before it is finished. --%>
    !{String lineColor = i == 1 ? "" : line + (i <= step ? " before:bg-orange-600" : " before:bg-gray-200");}
    @if(i < step)
      <li data-step="${keys.get(i - 1)}" data-state="done" class="${item} ${lineColor} text-gray-700"><span class="${dot} bg-orange-600 border-orange-600 text-[0.6875rem] text-white"><i class="fa fa-check"></i></span><span>${labels.get(i - 1)}</span></li>
    @elseif(i == step)
      <li data-step="${keys.get(i - 1)}" data-state="active" aria-current="step" class="${item} ${lineColor} text-gray-700"><span class="${dot} bg-white border-orange-600 ring-4 ring-orange-600/18 after:absolute after:bg-orange-600 after:rounded-full after:size-2"></span><span>${labels.get(i - 1)}</span></li>
    @else
      <li data-step="${keys.get(i - 1)}" data-state="pending" class="${item} ${lineColor} text-gray-400"><span class="${dot} bg-white border-gray-300"></span><span>${labels.get(i - 1)}</span></li>
    @endif
  @endfor
</ol>
