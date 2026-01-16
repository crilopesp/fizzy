module Card::Duplicatable
  extend ActiveSupport::Concern

  def duplicate
    board.cards.create!(
      title: title,
      description: duplicated_description,
      creator: Current.user
    ).tap do |card|
      duplicate_steps(card)
      card.publish
    end
  end

  private
    def duplicated_description
      return if description.blank?

      blob_mapping = duplicate_blobs
      replace_blob_references(description.to_trix_html, blob_mapping)
    end

    def duplicate_blobs
      attachments.each_with_object({}) do |attachment, mapping|
        original_blob = attachment.blob
        new_blob = original_blob.open do |file|
          ActiveStorage::Blob.create_and_upload!(
            io: file,
            filename: original_blob.filename,
            content_type: original_blob.content_type
          )
        end
        mapping[original_blob.signed_id] = new_blob.signed_id
      end
    end

    def replace_blob_references(html, blob_mapping)
      blob_mapping.reduce(html) do |content, (old_signed_id, new_signed_id)|
        content.gsub(old_signed_id, new_signed_id)
      end
    end

    def duplicate_steps(duplicate_card)
      steps.each do |step|
        duplicate_card.steps.create!(content: step.content, completed: step.completed)
      end
    end
end