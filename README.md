# Real Estate Video Marketing

A Clarity smart contract for managing real estate video production projects and deliverables. Tracks videography work from initial footage capture through final delivery.

The contract handles video project creation with property details, client information, and footage URLs. Each project can have multiple deliverables (edited videos, drone footage, property tours) that are tracked individually with delivery status and timestamps. Project status updates allow tracking work through stages like in-progress, review, and completed.

Built with string-ascii types for URLs and metadata storage, using composite map keys to efficiently organize deliverables by project. The counter-based project ID system ensures unique identifiers for each video production job.
