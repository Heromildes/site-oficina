module ApplicationHelper
  def get_status_color_class(status)
    return 'bg-gray-100 text-gray-800' if status.blank?
    
    status_lower = status.downcase
    if status_lower == 'finalizado'
      'bg-green-100 text-green-800'
    elsif status_lower.include?('andamento')
      'bg-yellow-100 text-yellow-800'
    elsif status_lower.include?('aguardando')
      'bg-gray-100 text-gray-800'
    else
      'bg-gray-100 text-gray-800'
    end
  end

  def get_status_color(status)
    return '#6b7280' if status.blank?
    
    status_lower = status.downcase
    if status_lower.include?('aguardando pagamento') || status_lower.include?('aguardando aprovação')
      '#F59E0B'
    elsif status_lower.include?('não iniciado')
      '#6b7280'
    elsif status_lower.include?('em andamento')
      '#3B82F6'
    elsif status_lower.include?('finalizado')
      '#10B981'
    else
      '#6b7280'
    end
  end
end
