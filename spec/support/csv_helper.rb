# frozen_string_literal: true

# =============================================================================
# CSV HELPER
# =============================================================================
# Helper methods for loading and working with CSV test data.
#
# Usage:
#   include Helpers::CsvHelper
#   data = load_csv('login_test_data.csv')
#   data.each { |row| puts row['username'] }
# =============================================================================

require 'csv'

module Helpers
  module CsvHelper
    # Default path to fixtures directory
    FIXTURES_PATH = File.join(__dir__, '..', 'fixtures')

    # Load CSV file and return array of hashes
    # @param filename [String] CSV filename (relative to fixtures folder)
    # @param symbolize_keys [Boolean] Convert keys to symbols
    # @return [Array<Hash>] Array of row hashes
    def load_csv(filename, symbolize_keys: false)
      filepath = File.join(FIXTURES_PATH, filename)

      raise "CSV file not found: #{filepath}" unless File.exist?(filepath)

      rows = CSV.read(filepath, headers: true)

      if symbolize_keys
        rows.map { |row| row.to_h.transform_keys(&:to_sym) }
      else
        rows.map(&:to_h)
      end
    end

    # Load CSV and filter by column value
    # @param filename [String] CSV filename
    # @param column [String] Column name to filter
    # @param value [String] Value to match
    # @return [Array<Hash>] Filtered rows
    def load_csv_where(filename, column, value)
      load_csv(filename).select { |row| row[column] == value }
    end

    # Load CSV and get specific row by column value
    # @param filename [String] CSV filename
    # @param column [String] Column name
    # @param value [String] Value to find
    # @return [Hash, nil] First matching row or nil
    def find_csv_row(filename, column, value)
      load_csv(filename).find { |row| row[column] == value }
    end

    # Get all unique values from a CSV column
    # @param filename [String] CSV filename
    # @param column [String] Column name
    # @return [Array] Unique values
    def csv_column_values(filename, column)
      load_csv(filename).map { |row| row[column] }.uniq
    end

    # Count rows in CSV (excluding header)
    # @param filename [String] CSV filename
    # @return [Integer] Row count
    def csv_row_count(filename)
      load_csv(filename).length
    end

    module_function :load_csv, :load_csv_where, :find_csv_row,
                    :csv_column_values, :csv_row_count
  end
end
