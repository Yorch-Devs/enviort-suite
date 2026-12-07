# frozen_string_literal: true

SimpleCov.start 'rails' do
  minimum_coverage 1
  add_filter do |source_file|
    !source_file.filename.include?('app/forms') &&
    !source_file.filename.include?('app/helpers') &&
    !source_file.filename.include?('app/mixins') &&
    !source_file.filename.include?('app/models') &&
    !source_file.filename.include?('app/services')
  end
end
