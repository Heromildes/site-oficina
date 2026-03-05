module Uppercaseable
  extend ActiveSupport::Concern

  EXCLUDED_FIELDS = %w[encrypted_password reset_password_token email username].freeze

  included do
    before_save :upcase_string_fields
  end

  private

  def upcase_string_fields
    self.class.columns.each do |column|
      next unless [:string, :text].include?(column.type)
      next if EXCLUDED_FIELDS.include?(column.name)
      value = read_attribute(column.name)
      write_attribute(column.name, value.upcase) if value.is_a?(String)
    end
  end
end
