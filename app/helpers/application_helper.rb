# frozen_string_literal: true

module ApplicationHelper
  def format_amount(value)
    return number_with_delimiter(value, delimiter: " ") if value

    '0'
  end

  def sidebar_link(path)
    if current_page?(path)
      'rounded px-1 py-2 flex gap-2 items-center text-xs duration-300 w-full bg-blue-800 text-white'
    else
      'rounded px-1 py-2 flex gap-2 items-center text-xs duration-300 w-full text-gray-200 hover:bg-blue-800 hover:text-white'
    end
  end

  def menu_mobile_link(path)
    base_style = 'rounded px-1 py-2 flex gap-2 items-center text-xs duration-300 w-full'
    return "#{base_style} bg-blue-100 text-blue-700" if current_page?(path)

    "#{base_style} text-blue-700"
  end

  def currency_readable(value)
    value.blank? ? '--' : "#{number_to_currency(value)} USD"
  end

  def date_readable(date)
    I18n.l(date.to_time, format: :long)
  end
end
