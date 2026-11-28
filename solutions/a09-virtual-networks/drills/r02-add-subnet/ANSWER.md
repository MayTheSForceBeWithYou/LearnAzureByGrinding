# a09-r02-add-subnet

## Never both inline and child
Never declare the same subnet both inline (`properties.subnets` on the VNet) and as a child `Microsoft.Network/virtualNetworks/subnets` resource in one template. This drill uses the child resource only (`parent: vnet`). ARM incremental mode historically required inline `subnets` on the VNet PUT or existing subnets were deleted; the current Virtual Network API keeps existing subnets if the property is omitted, and Bicep's VNet scenarios tell you to manage subnets as children. Quote each page as written; do not blend them. Sources: <https://learn.microsoft.com/azure/azure-resource-manager/templates/deployment-modes> and <https://learn.microsoft.com/azure/azure-resource-manager/bicep/scenarios-virtual-networks>.
