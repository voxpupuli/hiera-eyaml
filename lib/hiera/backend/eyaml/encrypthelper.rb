require 'tempfile'
require 'fileutils'

class Hiera
  module Backend
    module Eyaml
      class EncryptHelper
        def self.write_important_file(args)
          require 'hiera/backend/eyaml/highlinehelper'
          filename = args[:filename]
          content = args[:content]
          mode = args[:mode]
          if File.file?("#{filename}") && !(HighlineHelper.confirm? "Are you sure you want to overwrite \"#{filename}\"?")
            raise StandardError,
                  'User aborted'
          end
          # File.write, not Kernel#open: a filename beginning with "|" makes
          # Kernel#open spawn a subprocess (IO.popen), so an attacker-controlled
          # key path (e.g. a planted ./.eyaml/config.yaml with
          # `pkcs7_public_key: "|cmd"`) would run a command on `eyaml createkeys`.
          # File.write always treats its argument as a filename, never a command.
          File.write("#{filename}", content)
          File.chmod(mode, filename) unless mode.nil?
        end

        def self.ensure_key_dir_exists(key_file)
          key_dir = File.dirname key_file

          return if File.directory? key_dir

          begin
            FileUtils.mkdir_p key_dir
            LoggingHelper.info "Created key directory: #{key_dir}"
          rescue StandardError
            raise StandardError, "Cannot create key directory: #{key_dir}"
          end
        end
      end
    end
  end
end
