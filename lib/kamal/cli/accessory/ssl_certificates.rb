class Kamal::Cli::Accessory::SslCertificates
  attr_reader :host, :accessory, :sshkit
  delegate :execute, :info, :upload!, to: :sshkit

  def initialize(host, accessory, sshkit)
    @host = host
    @accessory = accessory
    @sshkit = sshkit
  end

  def run
    if accessory.running_proxy? && accessory.proxy.custom_ssl_certificate?
      info "Writing SSL certificates for #{accessory.name} on #{host}"
      execute *accessory.create_ssl_directory
      if cert_content = accessory.proxy.certificate_pem_content
        upload!(StringIO.new(cert_content), accessory.proxy.host_tls_cert, mode: "0644")
      end
      if key_content = accessory.proxy.private_key_pem_content
        upload!(StringIO.new(key_content), accessory.proxy.host_tls_key, mode: "0644")
      end
    end
  end
end
