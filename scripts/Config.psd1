# Valores comuns a todos os scripts do projeto.
# Mudar aqui, nunca nos scripts.
@{
    DomainName    = 'atlantica.pt'
    NetBIOS       = 'ATLANTICA'
    DomainDN      = 'DC=atlantica,DC=pt'
    RootOU        = 'ATLANTICA'

    # No VMware a placa chama-se Ethernet0; no Hyper-V seria Ethernet.
    # Fuso horário de Lisboa (o Windows instala-se em Pacific Standard Time). Ver P04.
    TimeZone       = 'GMT Standard Time'

    InterfaceAlias = 'Ethernet0'
    PrefixLength   = 24

    # IPs por máquina (chave = nome sem o prefixo do site: SRV01 = LIS-SRV01)
    Lisboa = @{
        Subnet  = '192.168.10.0/24'
        Gateway = '192.168.10.254'
        SRV01    = '192.168.10.1'
        SRV02    = '192.168.10.2'
        PC001    = '192.168.10.3'
        SRV03    = '192.168.10.5'
    }

    Porto = @{
        Subnet  = '192.168.20.0/24'
        Gateway = '192.168.20.254'
        SRV01    = '192.168.20.1'
    }

    # Floresta parceira (Lab 2): Lusofrota, na mesma LAN da sede.
    Parceiro = @{
        DomainName = 'lusofrota.pt'
        NetBIOS    = 'LUSOFROTA'
        DomainDN   = 'DC=lusofrota,DC=pt'
        SRV01      = '192.168.10.4'
    }

    Faro  = @{ Subnet = '192.168.30.0/24' }
    Evora = @{ Subnet = '192.168.40.0/24' }
}
