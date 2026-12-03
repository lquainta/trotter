module ApplicationHelper
  AVATAR_COLORS = %w[ bg-amber-600 bg-emerald-600 bg-sky-600 bg-rose-600 bg-violet-600 bg-teal-600 ].freeze
  METERS_PER_UNIT = { "mi" => 1609.344, "km" => 1000.0 }.freeze

  # "system" follows the device's light/dark setting (see the dark variant in app/assets/tailwind/application.css).
  def current_theme
    Current.user&.theme || "system"
  end

  # The viewer's preference from Settings; logged-out visitors see miles.
  def current_distance_unit
    Current.user&.distance_unit || "mi"
  end

  # A colored circle with the user's first letter. A given username always gets the same color.
  def avatar_for(user, size: "size-10 text-base")
    tag.span user.username.first.upcase, aria: { hidden: true }, class: [
      "inline-flex shrink-0 items-center justify-center rounded-full font-semibold text-white",
      size, AVATAR_COLORS[user.username.sum % AVATAR_COLORS.size]
    ]
  end

  # A header link that tells screen readers (aria-current) and sighted users (underline) which page this is.
  def nav_link_to(name, path, **options)
    current = current_page?(path)
    link_to name, path, **options, aria: { current: ("page" if current) },
      class: [ options[:class], ("underline decoration-amber-600 decoration-2 underline-offset-8" if current) ]
  end

  # A horse's photo, or a horse emoji in a circle when it has none.
  def horse_photo(horse, size: "size-14 text-2xl", variant: :thumb)
    if horse.photo.attached? && horse.photo.persisted?
      image_tag horse.photo.variant(variant), alt: "Photo of #{horse.name}",
        class: [ "shrink-0 rounded-full border border-stone-200 object-cover dark:border-stone-800", size ]
    else
      tag.span "🐴", aria: { hidden: true }, class: [
        "inline-flex shrink-0 items-center justify-center rounded-full bg-amber-100 dark:bg-amber-950", size
      ]
    end
  end

  # "Quarter Horse · Bay · 12 years old"
  def horse_summary(horse)
    age = horse.age && (horse.age.zero? ? "Foaled this year" : "#{pluralize(horse.age, "year")} old")
    [ horse.breed, horse.color, age ].compact.join(" · ")
  end

  # 9656 => "6.00 mi", or "9.66 km"
  def format_distance(meters, unit = current_distance_unit)
    "#{number_with_precision(meters / METERS_PER_UNIT[unit], precision: 2)} #{unit}"
  end

  # 4800 => "1h 20m", 2700 => "45m", 615 => "10m 15s"
  def format_duration(seconds)
    hours, remainder = seconds.to_i.divmod(3600)
    minutes, seconds = remainder.divmod(60)
    if hours.positive? then "#{hours}h #{minutes}m"
    elsif seconds.positive? then "#{minutes}m #{seconds}s"
    else "#{minutes}m"
    end
  end

  # One part of a duration in seconds, for the h/m/s fields on Edit Ride: 3723 has 1 hour, 2 minutes, 3 seconds.
  def duration_part(seconds, part)
    hours, remainder = seconds.to_i.divmod(3600)
    minutes, seconds = remainder.divmod(60)
    { duration_hours: hours, duration_minutes: minutes, duration_seconds: seconds }.fetch(part)
  end

  # Time per mile or km: 9656 meters in 4800 seconds => "13:20 /mi"
  def format_pace(meters, seconds, unit = current_distance_unit)
    return "—" unless meters.to_f.positive?

    minutes, seconds = (seconds / (meters / METERS_PER_UNIT[unit])).round.divmod(60)
    format("%d:%02d /%s", minutes, seconds, unit)
  end

  # Distance per hour: 9656 meters in 4800 seconds => "4.5 mph", or "7.2 km/h"
  def format_speed(meters, seconds, unit = current_distance_unit)
    return "—" unless seconds.to_f.positive?

    per_hour = meters / METERS_PER_UNIT[unit] / (seconds / 3600.0)
    "#{number_with_precision(per_hour, precision: 1)} #{unit == "mi" ? "mph" : "km/h"}"
  end

  # A small SVG outline of a ride's route, for search results, where a full map per ride would be slow.
  # Longitude is scaled by cos(latitude) so the shape isn't stretched sideways.
  def route_outline(points, size: 64, label: "Route outline")
    return tag.span(class: "block shrink-0 rounded-md bg-stone-100 dark:bg-stone-800", style: "width: #{size}px; height: #{size}px") if points.blank? || points.size < 2

    mid_lat = points.sum(&:first) / points.size * Math::PI / 180
    xy = points.map { |lat, lng| [ lng * Math.cos(mid_lat), -lat ] }
    min_x, max_x = xy.map(&:first).minmax
    min_y, max_y = xy.map(&:last).minmax
    span = [ max_x - min_x, max_y - min_y, 1e-9 ].max
    pad = 8.0
    scale = (100 - 2 * pad) / span
    offset_x = pad + (100 - 2 * pad - (max_x - min_x) * scale) / 2
    offset_y = pad + (100 - 2 * pad - (max_y - min_y) * scale) / 2
    coordinates = xy.map { |x, y| format("%.1f,%.1f", offset_x + (x - min_x) * scale, offset_y + (y - min_y) * scale) }.join(" ")

    tag.svg(viewBox: "0 0 100 100", width: size, height: size, role: "img", aria: { label: label },
            class: "shrink-0 rounded-md bg-amber-50 text-amber-700 dark:bg-stone-800 dark:text-amber-500") do
      tag.polyline(points: coordinates, fill: "none", stroke: "currentColor", "stroke-width": 4,
                   "stroke-linecap": "round", "stroke-linejoin": "round")
    end
  end
end
