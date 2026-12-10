@import org.lattejava.fafc.model.BuildTimeView
@param BuildTimeView view

<%-- How long it took to build FusionAuth Free Cloud, next to the estimate of the FusionAuth team, for a pitch on a
     projector. It has the look of the brochure page. Every figure of the build comes from docs/timesheet.csv through
     the view, so nothing on this page states one. The estimate and what it is taken to mean are in BuildTimeView. --%>

<%-- Classes that several elements share. Tailwind reads them from here like any other class in a template. --%>
!{String card = "bg-white p-8 rounded shadow-panel";}
!{String container = "max-w-[88rem] mx-auto px-8 w-full";}
!{String dark = "bg-brand bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] overflow-hidden text-gray-300 lg:bg-position-[right_-22rem_top_-27rem,0_0,0_0] lg:bg-size-[48rem_auto,auto,auto]";}
!{String grow = "animate-grow origin-left motion-reduce:animate-none";}
!{String key = "inline-block mr-2 rounded-sm size-3.5";}
!{String kicker = "font-semibold text-[0.9375rem] text-orange-600 tracking-[0.08em] uppercase";}
!{String lead = "leading-[1.55] max-w-[60rem] mt-3 text-[1.25rem] text-gray-600";}
!{String raceLabel = "flex flex-wrap font-semibold gap-x-4 items-baseline justify-between text-[1.25rem] text-gray-900";}
!{String raceTrack = "bg-gray-100 h-12 mt-2 overflow-hidden rounded";}
!{String raceValue = "font-semibold tabular-nums text-[1.75rem] tracking-[-0.01em]";}
!{String section = "py-16";}
!{String tile = "bg-white/8 border border-white/16 p-6 rounded";}
!{String tileLabel = "font-semibold text-[1rem] text-gray-300 tracking-[0.02em] uppercase";}
!{String tileNote = "mt-3 text-[1.0625rem] text-gray-300";}
!{String tileValue = "font-semibold leading-none mt-4 tabular-nums text-[clamp(2.75rem,4.4vw,4.25rem)] text-white tracking-[-0.02em]";}
!{String times = "bg-linear-to-br from-highlight to-orange-700 flex flex-col items-center justify-center p-8 rounded shadow-panel text-center text-white";}
!{String timesValue = "font-semibold leading-none tabular-nums text-[clamp(4rem,7vw,6.5rem)] tracking-[-0.03em]";}
!{String title = "font-semibold leading-[1.15] mt-2 text-[clamp(2rem,3vw,2.75rem)] text-gray-900 tracking-[-0.02em]";}

<%-- The color of each person's part of a bar, by their place in the list of people. Claude's part is always orange. --%>
!{java.util.List<String> colors = java.util.List.of("bg-indigo-600", "bg-teal-500", "bg-blue-500", "bg-gray-500");}
!{String claudeColor = "bg-orange-500";}
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>Build time - FusionAuth Free Cloud</title>
  <meta name="robots" content="noindex">
  @template.layout.open-graph(title="FusionAuth Free Cloud was built in " + view.totalHours() + " hours", description="The whole system took " + view.totalHours() + " hours over " + view.calendarDays() + " days, by the timesheet. The FusionAuth team estimates " + BuildTimeView.ESTIMATE_MONTHS + " months.", path="/build-time", image="build-time")
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/app.css">
  <script src="/static/js/BarChart-0.1.0.js"></script>
</head>
<body class="bg-white text-[1.1875rem] text-gray-700 [&_a]:focus-visible:outline-2 [&_a]:focus-visible:outline-indigo-300 [&_a]:focus-visible:outline-offset-2 [&_a]:focus-visible:rounded">
<main data-page="build-time">
  <section class="${dark} pb-14 pt-10">
    <div class="${container}">
      <div class="flex items-center justify-between">
        <a href="/" aria-label="FusionAuth Free Cloud"><img src="/static/images/fusionauth-io/logo-white-orange.svg" class="w-44" alt="FusionAuth"></a>
        <p class="bg-white/8 border border-white/16 font-semibold px-3.5 py-1.5 rounded-full text-[0.9375rem] text-white tracking-wider uppercase"><i class="fa fa-stopwatch mr-1.5 text-highlight"></i>From the timesheet</p>
      </div>
      <p class="font-semibold mt-12 text-[1rem] text-highlight tracking-[0.08em] uppercase">FusionAuth Free Cloud &middot; Build time</p>
      <h1 class="font-semibold leading-[1.1] max-w-[72rem] mt-4 text-[clamp(2.25rem,3.8vw,3.5rem)] text-white tracking-[-0.02em] [&>b]:font-semibold [&>b]:text-highlight">Built in <b>${view.totalHours()} hours</b> over <b>${view.calendarDays()} days</b>. The FusionAuth team estimates <b>${BuildTimeView.ESTIMATE_MONTHS} months</b>.</h1>
      <div class="gap-5 grid grid-cols-1 mt-12 sm:grid-cols-2 xl:grid-cols-4">
        <div class="${tile} border-highlight/70">
          <p class="${tileLabel}">Total hours</p>
          <p class="${tileValue} text-highlight" data-figure="total-hours">${view.totalHours()}</p>
          <p class="${tileNote}">People and Claude, added together.</p>
        </div>
        <div class="${tile}">
          <p class="${tileLabel}">People hours</p>
          <p class="${tileValue}" data-figure="people-hours">${view.peopleHours()}</p>
          <p class="${tileNote}">${String.join(" and ", view.people())}: typing, code review, thinking.</p>
        </div>
        <div class="${tile}">
          <p class="${tileLabel}">Claude hours</p>
          <p class="${tileValue}" data-figure="claude-hours">${view.claudeHours()}</p>
          <p class="${tileNote}">Working time, without the waits.</p>
        </div>
        <div class="${tile}">
          <p class="${tileLabel}">Calendar days</p>
          <p class="${tileValue}" data-figure="calendar-days">${view.calendarDays()}</p>
          <p class="${tileNote}">First timesheet row to the last.</p>
        </div>
      </div>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <p class="${kicker}">The comparison</p>
      <h2 class="${title}">${view.totalHours()} hours against ${BuildTimeView.ESTIMATE_MONTHS} months</h2>
      <p class="${lead}">The estimate is taken as one engineer for ${BuildTimeView.ESTIMATE_WEEKS} weeks of 40 hours. A bigger team makes the gap wider.</p>
      <div class="gap-6 grid grid-cols-1 mt-8 lg:grid-cols-[minmax(0,3fr)_minmax(0,1fr)]">
        <div class="${card} space-y-7">
          <h3 class="font-semibold text-[1rem] text-gray-600 tracking-[0.04em] uppercase">Working hours</h3>
          <div>
            <p class="${raceLabel}"><span>This build</span><span class="${raceValue} text-orange-600">${view.totalHours()} hours</span></p>
            <div class="${raceTrack}"><div class="${grow} bg-highlight h-full min-w-1.5 rounded" data-bar-width="${view.hoursPercent()}"></div></div>
          </div>
          <div>
            <p class="${raceLabel}"><span>FusionAuth team estimate</span><span class="${raceValue} text-gray-700">${BuildTimeView.ESTIMATE_HOURS} hours</span></p>
            <div class="${raceTrack}"><div class="${grow} bg-gray-700 h-full rounded w-full"></div></div>
          </div>
        </div>
        <div class="${times}">
          <p class="${timesValue}" data-figure="hours-times">${view.hoursTimes()}x</p>
          <p class="font-semibold mt-3 text-[1.25rem]">fewer working hours</p>
        </div>
        <div class="${card} space-y-7">
          <h3 class="font-semibold text-[1rem] text-gray-600 tracking-[0.04em] uppercase">Calendar days</h3>
          <div>
            <p class="${raceLabel}"><span>This build</span><span class="${raceValue} text-orange-600">${view.calendarDays()} days</span></p>
            <div class="${raceTrack}"><div class="${grow} bg-highlight h-full min-w-1.5 rounded" data-bar-width="${view.calendarPercent()}"></div></div>
          </div>
          <div>
            <p class="${raceLabel}"><span>FusionAuth team estimate</span><span class="${raceValue} text-gray-700">${BuildTimeView.ESTIMATE_CALENDAR_DAYS} days</span></p>
            <div class="${raceTrack}"><div class="${grow} bg-gray-700 h-full rounded w-full"></div></div>
          </div>
        </div>
        <div class="${times}">
          <p class="${timesValue}" data-figure="calendar-times">${view.calendarTimes()}x</p>
          <p class="font-semibold mt-3 text-[1.25rem]">sooner on the calendar</p>
        </div>
      </div>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">Who spent it</p>
      <h2 class="${title}">Hours by day</h2>
      <p class="flex flex-wrap gap-x-7 gap-y-2 mt-6 text-[1.0625rem] text-gray-900">
        @for(int i = 0; i < view.people().size(); i++)
          <span><span class="${key} ${colors.get(i % colors.size())}"></span>${view.people().get(i)}</span>
        @endfor
        <span><span class="${key} ${claudeColor}"></span>${BuildTimeView.CLAUDE}</span>
      </p>
      <div class="gap-6 grid grid-cols-1 mt-6 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
        <div class="${card} flex gap-6 items-end justify-around" data-chart="days">
          @for(BuildTimeView.Bar day : view.days())
            <div class="flex flex-1 flex-col items-center max-w-56">
              <p class="font-semibold tabular-nums text-[1.5rem] text-gray-900">${day.hoursDisplay()} h</p>
              <div class="flex h-80 items-end mt-2 w-full">
                <div class="animate-rise flex flex-col-reverse origin-bottom overflow-hidden rounded-t w-full motion-reduce:animate-none" data-bar-height="${day.percent()}">
                  @for(BuildTimeView.Segment segment : day.segments())
                    @if(segment.minutes() > 0)
                      <div class="${segment.claude() ? claudeColor : colors.get(segment.index() % colors.size())}" data-bar-height="${day.percent(segment)}" title="${segment.name()}: ${segment.minutesDisplay()} minutes"></div>
                    @endif
                  @endfor
                </div>
              </div>
              <p class="border-t-2 border-gray-300 font-semibold mt-0 pt-3 text-[1.0625rem] text-center text-gray-700 w-full">${day.label()}</p>
            </div>
          @endfor
        </div>
        <div class="${card} flex flex-col justify-center space-y-6" data-chart="totals">
          @for(BuildTimeView.Bar total : view.totals())
            <div>
              <p class="${raceLabel}"><span>${total.label()}</span><span class="${raceValue} text-gray-900">${total.hoursDisplay()} h</span></p>
              <div class="${raceTrack} h-8">
                @for(BuildTimeView.Segment segment : total.segments())
                  <div class="${grow} ${segment.claude() ? claudeColor : colors.get(segment.index() % colors.size())} h-full rounded" data-bar-width="${total.percent()}"></div>
                @endfor
              </div>
            </div>
          @endfor
        </div>
      </div>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <p class="${kicker}">Where it went</p>
      <h2 class="${title}">Minutes by task</h2>
      <p class="${lead}">Every task in the timesheet, longest first. The whole system is on this list: the design, the app, the AWS setup, the login theme, the tests, and production.</p>
      <div class="${card} mt-8 space-y-2.5" data-chart="tasks">
        @for(BuildTimeView.Bar task : view.tasks())
          <div class="gap-x-4 grid grid-cols-1 items-center md:grid-cols-[19rem_minmax(0,1fr)_4.5rem]">
            <p class="font-medium text-[1.0625rem] text-gray-900 truncate md:text-right">${task.label()}</p>
            <div class="bg-gray-100 h-7 overflow-hidden rounded">
              <div class="${grow} flex h-full min-w-1 overflow-hidden rounded" data-bar-width="${task.percent()}">
                @for(BuildTimeView.Segment segment : task.segments())
                  @if(segment.minutes() > 0)
                    <div class="${segment.claude() ? claudeColor : colors.get(segment.index() % colors.size())} h-full" data-bar-width="${task.percent(segment)}" title="${segment.name()}: ${segment.minutesDisplay()} minutes"></div>
                  @endif
                @endfor
              </div>
            </div>
            <p class="font-semibold tabular-nums text-[1.0625rem] text-gray-900">${task.minutesDisplay()} min</p>
          </div>
        @endfor
      </div>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">Read before quoting</p>
      <h2 class="${title}">How the time is counted</h2>
      <ul class="${card} leading-[1.55] list-disc mt-8 pl-14 space-y-3 text-[1.125rem] [&_b]:font-semibold [&_b]:text-gray-900">
        <li><b>People:</b> time typing messages to Claude, estimated at 200 characters a minute, plus the minutes they gave for code review, reading, and thinking.</li>
        <li><b>Claude:</b> time from a message arriving to the end of the work on it. Waits on a person or a background run are left out.</li>
        <li><b>Total:</b> people and Claude added together, though a person often waited while Claude worked.</li>
        <li><b>Estimate:</b> ${BuildTimeView.ESTIMATE_MONTHS} months is the figure the FusionAuth team gave. It is counted here as ${BuildTimeView.ESTIMATE_WEEKS} weeks: ${BuildTimeView.ESTIMATE_HOURS} working hours for one engineer, or ${BuildTimeView.ESTIMATE_CALENDAR_DAYS} calendar days.</li>
        <li><b>Not counted:</b> Claude's time keeping the timesheet.</li>
      </ul>
    </div>
  </section>
</main>

<footer class="bg-gray-900 border-t border-white/8 py-10 text-[1rem] text-gray-400">
  <div class="${container}">
    <p>&copy; ${java.time.Year.now().getValue()} FusionAuth &middot; Build figures come from the project timesheet.</p>
  </div>
</footer>
</body>
</html>
