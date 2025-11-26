Vagrant.configure("2") do |config|
  config.vm.box = "almalinux/8" 

  # VM Principal (Producción)
  config.vm.provider "virtualbox" do |vb|
    vb.name = "drp-web-primary"
    vb.memory = 2048
    vb.cpus = 2
    vb.check_guest_additions = false
  end
end
